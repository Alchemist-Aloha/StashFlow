import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:offline_video_captions/offline_video_captions.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/data/graphql/media_headers_provider.dart';
import '../../../../core/data/preferences/secure_storage_provider.dart';
import '../../../../core/data/services/cast_service.dart';
import '../../../../core/data/server_profiles/server_profiles_provider.dart';
import '../../../scenes/data/local_captions/caption_audio_decoder.dart';

import '../../data/local_captions/caption_backends.dart';
import '../../data/local_captions/openai_caption_client.dart';

import 'local_caption_settings.dart';
import 'player_visibility_provider.dart';
import 'video_player_provider.dart';

export 'package:offline_video_captions/offline_video_captions.dart'
    show CaptionFrame, CaptionStatus;

enum LocalCaptionMode { off, transcribe, translate }

class LocalCaptions {
  const LocalCaptions({
    this.mode = LocalCaptionMode.off,
    this.player,
    this.frame = const CaptionFrame(CaptionStatus.ready),
  });
  final LocalCaptionMode mode;
  final Player? player;
  final CaptionFrame frame;
}

final localCaptionsProvider =
    NotifierProvider<LocalCaptionsNotifier, LocalCaptions>(
      LocalCaptionsNotifier.new,
    );

/// Route-independent ownership: generated captions belong to one global scene,
/// audio track and model pair. No recording permission or microphone is involved.
class LocalCaptionsNotifier extends Notifier<LocalCaptions> {
  int _generation = 0;
  CaptionSession? _session;
  CaptionWorker? _worker;
  Future<CaptionWorker>? _opening;
  CaptionAudioDecoder? _decoder;
  OpenAiCaptionClient? _remote;
  // Session-owned: captured and cancelled by _release before closing the worker.
  // ignore: cancel_subscriptions
  StreamSubscription<Track>? _track;
  Future<void> _cleanup = Future.value();

  @override
  LocalCaptions build() {
    if (!localCaptionsSupported) return const LocalCaptions();

    // A paused overlay can resume subscriptions during widget build. Let
    // Riverpod dispose and rebuild the session instead of writing state from
    // a credential listener. Rolling cookies retain the same session.
    ref.watch(activeProfileProvider);
    ref.watch(
      mediaHeadersProvider.select(
        (headers) => (
          headers.containsKey('Cookie'),
          headers['Authorization'],
          headers['ApiKey'],
        ),
      ),
    );
    ref.onDispose(() => unawaited(_release()));
    ref.listen(
      playerStateProvider.select((s) => (s.player, s.activeScene?.id)),
      (_, next) => unawaited(stop()),
    );
    ref.listen(playerStateProvider.select((s) => s.selectedSubtitleLanguage), (
      _,
      next,
    ) {
      if (next != null && next != 'none') {
        unawaited(stop());
      }
    });
    ref.listen(
      localCaptionSettingsProvider.select(
        (s) => (
          s.selected,
          s.translation,
          s.canTranscribe,
          s.options,
          (
            s.remote.enabled,
            s.remote.baseUrl,
            s.remote.speechModel,
            s.remote.translationModel,
            s.remote.translationBaseUrl,
          ),
        ),
      ),
      (_, next) => unawaited(stop()),
    );
    ref.listen(localCaptionSettingsProvider.select((s) => s.canTranslate), (
      _,
      available,
    ) {
      if (!available && state.mode == LocalCaptionMode.translate) {
        unawaited(stop());
      }
    });
    ref.listen(castServiceProvider.select((s) => s.isCasting), (_, casting) {
      if (casting) unawaited(stop());
    });
    // PiP, background and the miniplayer pause inference to save energy; the
    // session and its cached windows survive until the player is back.
    ref.listen(
      playerFocusedProvider,
      (_, focused) => _session?.paused = !focused,
    );
    return const LocalCaptions();
  }

  Future<void> _release() {
    ++_generation;
    final session = _session;
    final worker = _worker;
    final opening = _opening;
    final track = _track;
    _remote?.close();
    _remote = null;
    // Closing cancels any in-flight read first, so the session can settle.
    final decoderClosed = _decoder?.close().catchError((Object _) {});
    _session = null;
    _worker = null;
    _opening = null;
    _track = null;
    _decoder = null;
    final pending = session?.close();
    _cleanup = _cleanup
        .then((_) async {
          await track?.cancel();
          try {
            await pending;
          } finally {
            try {
              await decoderClosed;
            } finally {
              final ownedWorker = worker ?? await opening;
              await ownedWorker?.close();
            }
          }
        })
        .catchError((Object _) {
          // Native cleanup errors must not revive captions or interrupt playback.
        });
    return _cleanup;
  }

  Future<void> stop() {
    final released = _release();
    if (ref.mounted) state = const LocalCaptions();
    return released;
  }

  Future<void> setMode(LocalCaptionMode mode) async {
    final released = stop();
    final request = _generation;
    await released;
    if (!ref.mounted ||
        request != _generation ||
        mode == LocalCaptionMode.off ||
        !localCaptionsSupported) {
      return;
    }
    final settings = ref.read(localCaptionSettingsProvider);
    final playback = ref.read(playerStateProvider);
    final player = playback.player;
    if (!settings.canTranscribe ||
        player == null ||
        playback.activeScene == null ||
        ref.read(castServiceProvider).isCasting ||
        (mode == LocalCaptionMode.translate && !settings.canTranslate)) {
      return;
    }
    final playlist = player.state.playlist;
    if (playlist.medias.isEmpty) return;
    final media = playlist.medias[playlist.index];
    final generation = ++_generation;
    state = LocalCaptions(
      mode: mode,
      player: player,
      frame: const CaptionFrame(CaptionStatus.preparing),
    );
    try {
      await ref.read(playerStateProvider.notifier).setSubtitle('none');
      final options = settings.options;
      final translate = mode == LocalCaptionMode.translate;
      final remoteTranslation = translate && settings.remote.translationEnabled;
      final speech = settings.remote.enabled ? null : settings.model!;
      final translations = translate && !remoteTranslation
          ? settings.translationsFor(speech, options)
          : <LocalCaptionModel>[];
      CaptionModelStore? store;
      if (speech != null || translations.isNotEmpty) {
        final opened = await ref.read(captionModelStoreProvider.future);
        store = opened;
        if (speech != null && !await opened.isInstalled(speech)) {
          throw StateError('Caption model unavailable');
        }
        for (final translation in translations) {
          if (!await opened.isInstalled(translation)) {
            throw StateError('Translation model unavailable');
          }
        }
      }
      OpenAiCaptionClient? remote;
      if (speech == null || remoteTranslation) {
        final storage = ref.read(secureStorageProvider);
        final apiKey = await storage.read(key: captionRemoteApiKey);
        final translationKey = await storage.read(
          key: captionRemoteTranslationApiKey,
        );
        if (!ref.mounted || generation != _generation) return;
        remote = _remote = OpenAiCaptionClient(
          settings.remote,
          apiKey ?? '',
          translationApiKey: translationKey ?? '',
        );
      }
      final temporary = await getTemporaryDirectory();
      if (!ref.mounted || generation != _generation) return;
      // A local speech worker also runs local translation; after API
      // transcription, a translation-only worker does.
      CaptionWorker? worker;
      if (speech != null || translations.isNotEmpty) {
        final pairs = [
          for (final translation in translations)
            (translation, store!.directory(translation).path),
        ];
        final opening = _opening = speech != null
            ? CaptionWorker.start(
                speech,
                store!.directory(speech).path,
                translations: pairs,
                options: options,
                recognizer: createSherpaRecognizer,
                translator: pairs.isEmpty ? null : createMarianTranslator,
              )
            : CaptionWorker.startTranslator(
                translations: pairs,
                options: options,
                translator: createMarianTranslator,
              );
        worker = await opening;
        // A stop during initialization transfers cleanup ownership to _release.
        if (!ref.mounted || generation != _generation) return;
        _opening = null;
        _worker = worker;
      }
      final decoder = _decoder = CaptionAudioDecoder();
      _startSession(
        mode,
        player,
        media,
        generation,
        options,
        decoder,
        cancel: () {
          decoder.cancel();
          remote?.cancel();
        },
        infer: (samples, start, end, isEnd) async {
          if (speech == null) {
            final cues = await remote!.process(
              samples,
              start,
              end,
              options,
              translate: remoteTranslation,
            );
            return worker == null ? cues : worker.translate(cues);
          }
          final cues = await worker!.process(
            samples,
            start,
            start,
            end,
            flush: isEnd,
          );
          return remoteTranslation
              ? remote!.translateCues(cues, options)
              : cues;
        },
        temporary: temporary,
      );
    } on Object catch (_) {
      if (generation == _generation) _opening = null;
      if (ref.mounted && generation == _generation) {
        // Never expose native errors: they can contain authenticated media URLs.
        state = LocalCaptions(
          mode: mode,
          player: player,
          frame: const CaptionFrame(CaptionStatus.failed),
        );
      }
    }
  }

  void _startSession(
    LocalCaptionMode mode,
    Player player,
    Media media,
    int generation,
    CaptionOptions options,
    CaptionAudioDecoder decoder, {
    required void Function() cancel,
    required Future<List<CaptionCue>> Function(
      Float32List samples,
      Duration start,
      Duration end,
      bool isEnd,
    )
    infer,
    required Directory temporary,
  }) {
    final headers = Map<String, String>.of(
      media.httpHeaders ?? ref.read(mediaHeadersProvider),
    );
    final audioTrack = player.state.track.audio.id;
    final session = _session = CaptionSession(
      position: () =>
          player.state.position -
          Duration(milliseconds: options.delayMilliseconds),
      windowDuration: Duration(seconds: options.windowSeconds),
      duration: () => player.state.duration,
      cancelDecode: cancel,
      onFrame: (frame) {
        if (ref.mounted && generation == _generation) {
          state = LocalCaptions(mode: mode, player: player, frame: frame);
        }
      },
      process: (start, end) async {
        final duration = player.state.duration;
        final isEnd = duration > Duration.zero && end >= duration;
        final samples = await decoder.read(
          url: media.uri,
          headers: headers,
          start: start,
          end: end,
          audioTrack: audioTrack,
          temporaryDirectory: temporary,
        );
        if (generation != _generation) return [];
        return infer(samples, start, end, isEnd);
      },
    );
    _track = player.stream.track.listen((track) {
      if (track.audio.id != audioTrack && generation == _generation) {
        unawaited(stop());
      }
    });
    session
      ..paused = !ref.read(playerFocusedProvider)
      ..start();
  }
}
