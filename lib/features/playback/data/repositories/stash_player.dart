import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';

import '../../../../core/data/auth/media_download.dart';
import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/utils/app_log_store.dart';
import '../../domain/playback_source.dart';
import 'player_mpv_properties_stub.dart'
    if (dart.library.io) 'player_mpv_properties_native.dart';
import 'stream_relay_stub.dart' if (dart.library.io) 'stream_relay_io.dart';

/// [Media.extras] key carrying the scene's full duration in milliseconds.
const stashDurationExtra = 'stashDurationMs';

/// Whether [url] is a Stash live transcode (`stream.mp4` / `stream.webm`).
///
/// These are ffmpeg pipes: no byte ranges, no known duration, and timestamps
/// restart at 0 even when Stash's `start=` parameter skips ahead.
bool isLiveTranscode(String url) =>
    const {'mp4', 'webm'}.contains(streamSourceKind(url));

/// A [Player] that presents Stash live transcodes on the scene's timeline.
///
/// While a live transcode is open, seeking reopens it with `start=`, and
/// position, buffer and duration are reported as absolute scene time, so
/// controls, resume saving, markers and media sessions need no special cases.
/// Other media pass straight through to [Player].
// shortcut: mpv playlist looping (feed loop mode) replays a live transcode
// from its last start offset, not 0:00; reopen at zero on completion if
// looping live sources matters.
class StashPlayer extends Player {
  StashPlayer({super.configuration, this._prepareRequest});

  final PreparePlaybackRequest? _prepareRequest;
  StreamSubscription<PlayerLog>? _authErrors;
  Media? _original;
  int _openRevision = 0;
  bool _allowAuthRetry = false;
  PlaybackCookie? _playbackCookie;

  /// Sent by mpv with every request of the open media, also for subtitles.
  /// Null until the media being opened is prepared.
  Map<String, String>? _headers;
  bool _wantsPlay = false;

  /// The selected external subtitle, also while it loads. mpv unloads it on
  /// every reopen, and the base state forgets it at the end of the file.
  SubtitleTrack? _subtitle;

  static final _unauthorized = RegExp(
    r'HTTP error 401\b|Server returned 401\b',
    caseSensitive: false,
  );

  /// The local relay playing [_relayed], which stays the reported media.
  RelayedStream? _relay;
  Media? _relayed;

  /// Media as opened by the caller, without `start=`; null when not live.
  Media? _live;
  Duration _offset = Duration.zero;
  Duration _liveDuration = Duration.zero;

  /// Scene time at which the current live transcode began.
  Duration get liveOffset => _offset;

  /// Callers compare and reuse the address, so never show them the relay's.
  Playlist _shown(Playlist playlist) {
    final relayed = _relayed;
    return relayed != null && playlist.medias.firstOrNull?.uri == _relay?.url
        ? Playlist([relayed], index: playlist.index)
        : playlist;
  }

  void _closeRelay() {
    _relay?.close();
    _relay = null;
    _relayed = null;
  }

  Duration _shift(Duration d) => _live == null ? d : d + _offset;

  @override
  PlayerState get state {
    var s = super.state;
    final subtitle = _subtitle;
    if (subtitle != null && s.track.subtitle != subtitle) {
      s = s.copyWith(track: s.track.copyWith(subtitle: subtitle));
    }
    s = s.copyWith(playlist: _shown(s.playlist));
    if (_live == null) return s;
    return s.copyWith(
      position: s.position + _offset,
      buffer: s.buffer + _offset,
      duration: _liveDuration > Duration.zero ? _liveDuration : s.duration,
    );
  }

  @override
  late final PlayerStream stream = _mapStream(super.stream);

  PlayerStream _mapStream(PlayerStream s) => PlayerStream(
    s.playlist.map(_shown),
    s.playing,
    s.completed,
    s.position.map(_shift),
    s.duration.map(
      (d) => _live != null && _liveDuration > Duration.zero ? _liveDuration : d,
    ),
    s.volume,
    s.rate,
    s.pitch,
    s.buffering,
    s.bufferingPercentage,
    s.buffer.map(_shift),
    s.playlistMode,
    s.audioParams,
    s.videoParams,
    s.audioBitrate,
    s.videoBitrate,
    s.audioDevice,
    s.audioDevices,
    s.track,
    s.tracks,
    s.width,
    s.height,
    s.subtitle,
    s.log,
    s.error,
  );

  @override
  Future<void> open(Playable playable, {bool play = true}) async {
    _original = playable is Media ? playable : null;
    _subtitle = null;
    _wantsPlay = play;
    _headers = null;
    _allowAuthRetry = true;
    _playbackCookie = null;
    final revision = ++_openRevision;
    if (playable is Media && isLiveTranscode(playable.uri)) {
      final ms = playable.extras?[stashDurationExtra];
      // Keep the known length when switching from a seekable source.
      final known = _live == null ? super.state.duration : _liveDuration;
      _liveDuration = ms is int ? Duration(milliseconds: ms) : known;
      _live = playable;
      return _openLive(playable.start ?? Duration.zero, revision);
    }
    _live = null;
    _offset = Duration.zero;
    final prepared = playable is Media
        ? await _prepare(playable, revision)
        : playable;
    if (revision != _openRevision) return;
    await _setSubDelay(Duration.zero);
    if (revision != _openRevision) return;
    final local = prepared is Media ? await _throughRelay(prepared) : null;
    if (revision != _openRevision) return _closeRelay();
    await super.open(local ?? prepared, play: _wantsPlay);
  }

  Future<Media?> _throughRelay(Media media) async {
    _closeRelay();
    if (streamSourceKind(media.uri) != 'direct') return null;
    final headers = media.httpHeaders ?? const <String, String>{};
    final relay = await relayStream(media.uri, headers);
    if (relay == null) return null;
    _relay = relay;
    _relayed = media;
    // Where mpv has its own curl client, that drops cookies when redirected.
    await applyPlayerMpvProperties(platform, const {'curl-enabled': 'no'});
    // Subtitles and redirected requests still need the headers.
    return Media(
      relay.url,
      httpHeaders: headers,
      extras: media.extras,
      start: media.start,
      end: media.end,
    );
  }

  @override
  Future<void> seek(Duration duration) async {
    final live = _live;
    if (live == null) return super.seek(duration);
    final revision = ++_openRevision;
    _allowAuthRetry = true;
    _playbackCookie = null;
    await _openLive(duration, revision);
    if (revision == _openRevision) _restoreSubtitle();
  }

  @override
  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    final previous = _subtitle;
    final selected = _subtitle = track.uri || track.data ? track : null;
    try {
      final loadable = await _prepareSubtitle(track);
      if (!identical(_subtitle, selected)) return;
      await super.setSubtitleTrack(loadable);
    } on Object catch (error) {
      // The media did not load. Keep the track for a reopen, such as the one
      // after an expired session.
      if (error is StateError && selected != null) return;
      // mpv keeps the previous track when an external one cannot be loaded.
      if (identical(_subtitle, selected)) _subtitle = previous;
      rethrow;
    }
  }

  /// mpv loads an external subtitle with the headers of its video. When the
  /// two need different ones, the subtitle is downloaded here instead.
  Future<SubtitleTrack> _prepareSubtitle(SubtitleTrack track) async {
    final prepare = _prepareRequest;
    if (kIsWeb || !track.uri || prepare == null) return track;
    final request = await prepare(
      track.id,
      headers: _original?.httpHeaders,
      recovers: true,
    );
    if (request.headers.isEmpty == _headers?.isEmpty) return track;
    final (:response, uri: _) = await getMedia(
      Uri.parse(request.url),
      headers: request.headers,
    );
    if (response.statusCode != 200) {
      throw Exception('Subtitle unavailable');
    }
    return SubtitleTrack.data(
      utf8.decode(response.bodyBytes, allowMalformed: true),
      title: track.title,
      language: track.language,
    );
  }

  /// Adds the external subtitle again after a reopen, without holding up the
  /// caller until the stream has loaded.
  void _restoreSubtitle() {
    final subtitle = _subtitle;
    if (subtitle == null) return;
    unawaited(
      setSubtitleTrack(subtitle).catchError(
        (Object error, StackTrace stackTrace) => AppLogStore.instance.addError(
          'restoreSubtitle',
          error,
          stackTrace,
          source: 'stash_player',
        ),
      ),
    );
  }

  Future<void> _openLive(
    Duration start,
    int revision, {
    Media? prepared,
  }) async {
    final live = _live!;
    final clamped = start < Duration.zero ? Duration.zero : start;
    final media = prepared ?? await _prepare(live, revision);
    if (revision != _openRevision) return;
    final uri = Uri.parse(media.uri);
    final url = uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        'start': (clamped.inMilliseconds / 1000).toStringAsFixed(3),
      },
    );
    _offset = clamped;
    await super.open(
      Media(
        url.toString(),
        extras: media.extras,
        httpHeaders: media.httpHeaders,
      ),
      play: _wantsPlay,
    );
    // Subtitles use scene time; the transcode's clock starts at [start].
    if (revision == _openRevision) await _setSubDelay(-clamped);
  }

  Future<Media> _prepare(Media media, int revision) async {
    final prepare = _prepareRequest;
    if (prepare == null) return media;
    final request = await prepare(
      media.uri,
      headers: media.httpHeaders,
      recovers: true,
    );
    if (revision != _openRevision) return media;
    _headers = request.headers;
    final cookie = request.headers['Cookie'];
    _playbackCookie = kIsWeb || cookie == null
        ? null
        : (origin: Uri.parse(request.url).origin, header: cookie);
    if (_playbackCookie != null) {
      _authErrors ??= stream.log.listen((log) {
        final cookie = _playbackCookie;
        if (!_allowAuthRetry ||
            cookie == null ||
            log.level != 'error' ||
            !(_unauthorized.hasMatch(log.text) ||
                log.text.startsWith('Failed to open ') ||
                log.text == 'Failed to recognize file format.')) {
          return;
        }
        final original = _original;
        if (original == null) return;
        _allowAuthRetry = false;
        unawaited(_checkPlaybackSession(original, cookie));
      });
    }
    return Media(
      request.url,
      httpHeaders: request.headers,
      extras: media.extras,
      start: media.start,
      end: media.end,
    );
  }

  Future<void> _checkPlaybackSession(
    Media original,
    PlaybackCookie cookie,
  ) async {
    final revision = _openRevision;
    final position = state.position;
    try {
      // Some native builds expose only a generic file error on HTTP 401 or
      // after Stash redirects a stream to its HTML login page. Probe the
      // player's cookie before deciding whether to reopen.
      final request = await _prepareRequest!(
        original.uri,
        headers: original.httpHeaders,
        previousCookie: cookie,
      );
      if (revision != _openRevision || !request.renewed) return;
      final media = Media(
        request.url,
        httpHeaders: request.headers,
        extras: original.extras,
        start: position,
        end: original.end,
      );
      _headers = request.headers;
      final freshCookie = request.headers['Cookie'];
      _playbackCookie = freshCookie == null
          ? null
          : (origin: Uri.parse(request.url).origin, header: freshCookie);
      if (_live != null) {
        await _openLive(position, revision, prepared: media);
      } else {
        await super.open(media, play: _wantsPlay);
        _closeRelay();
      }
      if (revision == _openRevision) _restoreSubtitle();
    } on Exception catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'recoverPlaybackSession',
        error,
        stackTrace,
        source: 'stash_player',
      );
      if (revision == _openRevision) await stop();
    }
  }

  @override
  Future<void> play() {
    _wantsPlay = true;
    return super.play();
  }

  @override
  Future<void> pause() {
    _wantsPlay = false;
    return super.pause();
  }

  @override
  Future<void> stop() {
    _openRevision++;
    _original = null;
    _subtitle = null;
    _closeRelay();
    return super.stop();
  }

  @override
  Future<void> dispose() async {
    _openRevision++;
    _original = null;
    _closeRelay();
    await _authErrors?.cancel();
    await super.dispose();
  }

  Future<void> _setSubDelay(Duration delay) => applyPlayerMpvProperties(
    platform,
    {'sub-delay': (delay.inMilliseconds / 1000).toStringAsFixed(3)},
  );
}
