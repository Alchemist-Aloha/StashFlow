import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/preview_video_controls_theme.dart';

import '../../../../helpers/image_clip_test_helpers.dart';

class _PreviewStreams extends FakeClipStreams {
  @override
  Stream<bool> get completed => const Stream.empty();
  @override
  Stream<Duration> get buffer => const Stream.empty();
}

class _PreviewPlayer extends FakeClipPlayer {
  final _streams = _PreviewStreams();

  @override
  FakeClipStreams get events => _streams;
}

void main() {
  testWidgets(
    'one Android tap anywhere on an inset preview reveals a usable seek bar',
    (tester) async {
      final player = _PreviewPlayer();
      addTearDown(player.dispose);
      final controller = FakeClipVideoController(player);
      await tester.pumpWidget(
        MaterialApp(
          home: Theme(
            data: AppTheme.lightTheme.copyWith(
              platform: TargetPlatform.android,
            ),
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 288,
                  height: 162,
                  child: PreviewVideoControlsTheme(
                    child: Video(
                      controller: controller,
                      controls: taggerVideoControls,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final video = tester.getRect(find.byType(Video));
      final seek = find.byType(MaterialSeekBar);
      expect(seek.hitTestable(), findsOneWidget);
      for (final x in [2.0, video.width / 2, video.width - 2]) {
        await tester.pump(const Duration(seconds: 4));
        expect(seek, findsNothing);
        await tester.tapAt(video.topLeft + Offset(x, video.height / 2));
        await tester.pump();
        expect(
          find.byType(MaterialPlayOrPauseButton).hitTestable(),
          findsOneWidget,
        );
        expect(seek.hitTestable(), findsOneWidget);
        expect(player.seeks, isEmpty);
      }
      final gesture = await tester.startGesture(tester.getCenter(seek));
      await tester.pump(const Duration(seconds: 4));
      expect(seek, findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(player.seeks.single, const Duration(seconds: 50));
      await tester.pump(const Duration(seconds: 4));
      expect(seek, findsNothing);
    },
  );

  testWidgets('preview control insets follow live UI scale on both platforms', (
    tester,
  ) async {
    final scale = ValueNotifier(0.8);
    addTearDown(scale.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder<double>(
          valueListenable: scale,
          child: const PreviewVideoControlsTheme(child: SizedBox()),
          builder: (context, factor, child) => Theme(
            data: AppTheme.buildTheme(
              Brightness.dark,
              Colors.teal,
              fontSizeFactor: factor,
            ),
            child: child!,
          ),
        ),
      ),
    );

    for (final factor in [0.8, 1.0, 1.5]) {
      scale.value = factor;
      await tester.pump();
      final mobile = tester.widget<MaterialVideoControlsTheme>(
        find.byType(MaterialVideoControlsTheme),
      );
      final desktop = tester.widget<MaterialDesktopVideoControlsTheme>(
        find.byType(MaterialDesktopVideoControlsTheme),
      );
      final seekMargin = EdgeInsets.fromLTRB(
        12 * factor,
        0,
        12 * factor,
        8 * factor,
      );
      expect(
        mobile.normal.bottomButtonBarMargin,
        seekMargin.copyWith(right: 4 * factor),
      );
      expect(mobile.normal.seekBarMargin, seekMargin);
      expect(desktop.normal.bottomButtonBarMargin, seekMargin);
      expect(desktop.normal.seekBarMargin, seekMargin);
      expect(mobile.fullscreen, same(mobile.normal));
      expect(desktop.fullscreen, same(desktop.normal));
      expect(tester.takeException(), isNull);
    }
  });
}
