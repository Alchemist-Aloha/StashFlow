import 'dart:async';
import 'dart:io';

import 'package:offline_video_captions/offline_video_captions.dart';

/// Replay timestamped recognizer output without a player, model or network.
Future<void> main() async {
  final playback = Stopwatch()..start();
  const length = Duration(seconds: 4);
  final session = CaptionSession(
    position: () => playback.elapsed,
    duration: () => length,
    cancelDecode: playback.stop,
    onFrame: (frame) {
      if (frame.text.isNotEmpty) stdout.writeln(frame.text);
    },
    process: (start, end) async => captionCuesFromTokens(
      tokens: const ['▁Hello', '▁world!', '▁Second', '▁phrase.'],
      timestamps: const [0.25, 0.75, 2.0, 2.5],
      audioStart: Duration.zero,
      windowStart: start,
      windowEnd: end,
      language: 'en',
    ),
  );
  try {
    session.start();
    await Future<void>.delayed(length);
  } finally {
    await session.close();
  }
}
