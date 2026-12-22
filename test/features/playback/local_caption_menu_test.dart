import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_video_captions/offline_video_captions.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart' as mk;
import 'package:media_kit_video/media_kit_video.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/local_caption_settings.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/local_captions_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/widgets/local_caption_overlay.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/subtitle_presentation.dart';
import 'package:stash_app_flutter/features/playback/presentation/widgets/video_controls/scene_subtitle_menu.dart';
import 'package:stash_app_flutter/core/data/graphql/media_headers_provider.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';

import '../../helpers/test_helpers.dart';
import 'caption_test_helpers.dart';

class _Scene extends Fake implements Scene {
  @override
  String get id => 'scene';
  @override
  List<VideoCaption> get captions => const [];
}

class _CaptionedScene extends _Scene {
  @override
  List<VideoCaption> get captions => const [
    VideoCaption(languageCode: '00', captionType: 'srt'),
    VideoCaption(languageCode: 'en', captionType: 'srt'),
    VideoCaption(languageCode: 'en', captionType: 'vtt'),
  ];
}

class _Player extends Fake implements mk.Player {
  @override
  mk.PlayerState get state => mk.PlayerState(subtitle: ['generated phrase']);
  @override
  mk.PlayerStream get stream => _SubtitleStream();
}

class _SubtitleStream extends Fake implements mk.PlayerStream {
  @override
  Stream<List<String>> get subtitle => const Stream.empty();
}

class _Controller extends Fake implements VideoController {
  _Controller(this.player);
  @override
  final mk.Player player;
}

class _Playback extends PlayerState {
  _Playback(this.player, this.scene, {this.language, this.type});
  final String? language, type;
  final mk.Player player;
  final Scene scene;
  bool exited = false, synchronized = false;
  @override
  GlobalPlayerState build() => GlobalPlayerState(
    player: player,
    activeScene: scene,
    isFullScreen: true,
    selectedSubtitleLanguage: language,
    selectedSubtitleType: type,
  );
  @override
  void requestExitFullscreen() {
    exited = true;
  }

  @override
  void syncBackgroundToActiveScene(BuildContext context) {
    synchronized = true;
  }
}

class _Models extends LocalCaptionSettingsNotifier {
  _Models(this.downloaded);
  final bool downloaded;
  @override
  LocalCaptionSettings build() => LocalCaptionSettings(
    loading: false,
    installed: downloaded ? {'zipformer-en', 'marian-en-zh'} : {},
    selected: 'zipformer-en',
    translation: 'marian-en-zh',
  );
}

class _Captions extends LocalCaptionsNotifier {
  _Captions(this.player);
  final mk.Player player;
  LocalCaptionMode get mode => state.mode;
  @override
  LocalCaptions build() => const LocalCaptions();
  @override
  Future<void> setMode(LocalCaptionMode mode, {String? subtitleUrl}) async {
    state = LocalCaptions(
      mode: mode,
      player: player,
      frame: const CaptionFrame(CaptionStatus.ready, 'generated phrase'),
    );
  }

  @override
  Future<void> stop() async {
    state = const LocalCaptions();
  }
}

class _AvailableModels extends LocalCaptionSettingsNotifier {
  @override
  LocalCaptionSettings build() => const LocalCaptionSettings(
    selected: 'zipformer-en',
    installed: {'zipformer-en'},
    options: CaptionOptions(outputLanguage: 'zh'),
  );

  void translationAvailable(bool available) {
    state = LocalCaptionSettings(
      selected: state.selected,
      options: state.options,
      installed: {'zipformer-en', if (available) 'marian-en-zh'},
    );
  }
}

class _ObservedCaptions extends LocalCaptionsNotifier {
  void transcribe() {
    state = const LocalCaptions(mode: LocalCaptionMode.transcribe);
  }

  void showTranslation() {
    state = const LocalCaptions(mode: LocalCaptionMode.translate);
  }
}

void main() {
  for (final size in [const Size(320, 180), const Size(1920, 1080)]) {
    for (final scale in [0.5, 1.0, 2.0]) {
      for (final textScale in [1.0, 1.6]) {
        testWidgets(
          'SRT and transcription render at the same size at $size / $scale / $textScale',
          (tester) async {
            await tester.binding.setSurfaceSize(size);
            addTearDown(() => tester.binding.setSurfaceSize(null));
            final player = _Player();
            final captions = _Captions(player);
            await pumpTestWidget(
              tester,
              overrides: [
                playerStateProvider.overrideWith(
                  () => _Playback(player, _Scene()),
                ),
                localCaptionsProvider.overrideWith(() => captions),
              ],
              child: Theme(
                data: AppTheme.buildTheme(
                  Brightness.dark,
                  Colors.teal,
                  fontSizeFactor: scale,
                ),
                child: MediaQuery(
                  data: MediaQueryData(
                    size: size,
                    textScaler: TextScaler.linear(textScale),
                  ),
                  child: Builder(
                    builder: (context) {
                      final presentation = subtitlePresentation(
                        context,
                        fontSize: 18,
                        textAlign: TextAlign.center,
                        bottomPadding: 0,
                      );
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          SubtitleView(
                            controller: _Controller(player),
                            configuration: presentation,
                          ),
                          GeneratedCaptionOverlay(
                            player: player,
                            presentation: presentation,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            );
            await captions.setMode(LocalCaptionMode.transcribe);
            await tester.pumpAndSettle();
            final srt = find.descendant(
              of: find.byType(SubtitleView),
              matching: find.byType(Text),
            );
            final generated = find.descendant(
              of: find.byType(GeneratedCaptionOverlay),
              matching: find.byType(Text),
            );
            for (final finder in [srt, generated]) {
              final text = tester.widget<Text>(finder);
              final scaler =
                  text.textScaler ??
                  MediaQuery.textScalerOf(tester.element(finder));
              expect(
                scaler.scale(text.style!.fontSize!),
                closeTo(18 * scale * textScale, 0.001),
              );
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('menu checks only the caption that this scene offers', (
    tester,
  ) async {
    final player = _Player(), scene = _CaptionedScene();
    for (final (language, type, checked) in [
      (null, null, 'None'),
      ('en', 'vtt', 'EN (vtt)'),
      ('fr', 'vtt', 'None'),
    ]) {
      await pumpTestWidget(
        tester,
        overrides: [
          playerStateProvider.overrideWith(
            () => _Playback(player, scene, language: language, type: type),
          ),
          localCaptionSettingsProvider.overrideWith(() => _Models(false)),
          localCaptionsProvider.overrideWith(() => _Captions(player)),
        ],
        child: Scaffold(
          key: UniqueKey(),
          body: SceneSubtitleMenu(
            controller: _Controller(player),
            scene: scene,
          ),
        ),
      );
      await tester.tap(find.byTooltip('Select subtitle'));
      await tester.pumpAndSettle();
      final items = tester
          .widgetList<CheckedPopupMenuItem<String>>(
            find.byType(CheckedPopupMenuItem<String>),
          )
          .where((item) => item.checked);
      expect(items.map((item) => (item.child! as Text).data), [
        checked,
      ], reason: '$language ($type)');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('rolling cookies keep captions but new credentials stop them', (
    tester,
  ) async {
    final captions = _ObservedCaptions();
    var headers = {'Cookie': 'session=first'};
    await pumpTestWidget(
      tester,
      overrides: [
        playerStateProvider.overrideWith(() => _Playback(_Player(), _Scene())),
        localCaptionSettingsProvider.overrideWith(_AvailableModels.new),
        localCaptionsProvider.overrideWith(() => captions),
        mediaHeadersProvider.overrideWith((ref) => headers),
      ],
      child: Consumer(
        builder: (context, ref, _) =>
            Text(ref.watch(localCaptionsProvider).mode.name),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.text('off')),
      listen: false,
    );
    captions.transcribe();
    headers = {'Cookie': 'session=renewed'};
    container.invalidate(mediaHeadersProvider);
    await tester.pumpAndSettle();
    expect(find.text('transcribe'), findsOneWidget);
    headers = {'ApiKey': 'new-key'};
    container.invalidate(mediaHeadersProvider);
    await tester.pumpAndSettle();
    expect(find.text('off'), findsOneWidget);
  });

  testWidgets('installing a translation model does not stop transcription', (
    tester,
  ) async {
    final models = _AvailableModels(), captions = _ObservedCaptions();
    final player = _Player(), scene = _Scene();
    await pumpTestWidget(
      tester,
      overrides: [
        playerStateProvider.overrideWith(() => _Playback(player, scene)),
        localCaptionSettingsProvider.overrideWith(() => models),
        localCaptionsProvider.overrideWith(() => captions),
      ],
      child: Consumer(
        builder: (context, ref, _) =>
            Text(ref.watch(localCaptionsProvider).mode.name),
      ),
    );
    captions.transcribe();
    await tester.pumpAndSettle();
    expect(find.text('transcribe'), findsOneWidget);
    models.translationAvailable(true);
    await tester.pumpAndSettle();
    expect(find.text('transcribe'), findsOneWidget);
    captions.showTranslation();
    await tester.pumpAndSettle();
    models.translationAvailable(false);
    await tester.pumpAndSettle();
    expect(find.text('off'), findsOneWidget);
  });

  testWidgets(
    'one transcription action offers optional translation and None stops both',
    (tester) async {
      final player = _Player(), scene = _Scene();
      final captions = _Captions(player);
      final selected = <String?>[];
      await pumpTestWidget(
        tester,
        overrides: [
          playerStateProvider.overrideWith(() => _Playback(player, scene)),
          localCaptionSettingsProvider.overrideWith(() => _Models(true)),
          localCaptionsProvider.overrideWith(() => captions),
        ],
        child: Scaffold(
          body: Stack(
            children: [
              SceneSubtitleMenu(
                controller: _Controller(player),
                scene: scene,
                onSubtitleSelected: selected.add,
              ),
              GeneratedCaptionOverlay(player: player),
              GeneratedCaptionOverlay(player: _Player()),
            ],
          ),
        ),
      );
      await tester.tap(find.byTooltip('Select subtitle'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.ancestor(
          of: find.text('Generate captions…'),
          matching: find.byType(CheckedPopupMenuItem<String>),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Apply'));
      await tester.pumpAndSettle();
      expect(find.text('generated phrase'), findsOneWidget);
      final cue = tester.widget<Text>(find.text('generated phrase'));
      final presentation = subtitlePresentation(
        tester.element(find.text('generated phrase')),
        fontSize: 18,
        textAlign: TextAlign.center,
        bottomPadding: 0,
      );
      expect(cue.style, presentation.style);
      expect(cue.textAlign, presentation.textAlign);
      expect(cue.style!.fontSize, 18);
      expect(captions.mode, LocalCaptionMode.transcribe);
      await tester.tap(find.byTooltip('Select subtitle'));
      await tester.pumpAndSettle();
      expect(find.text('Manage subtitle models'), findsNothing);
      final action = tester.widget<CheckedPopupMenuItem<String>>(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'Generate captions…'),
      );
      expect(action.checked, isTrue);
      await tester.tap(
        find.ancestor(
          of: find.text('Generate captions…'),
          matching: find.byType(CheckedPopupMenuItem<String>),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      const engine = 'caption-translation-engine';
      await pickCaptionEngine(tester, engine, 'On device');
      await tester.tap(find.widgetWithText(FilledButton, 'Apply'));
      await tester.pumpAndSettle();
      expect(captions.mode, LocalCaptionMode.translate);
      expect(find.text('generated phrase'), findsOneWidget);
      await tester.tap(find.byTooltip('Select subtitle'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CheckedPopupMenuItem<String>>(
              find.widgetWithText(
                CheckedPopupMenuItem<String>,
                'Generate captions…',
              ),
            )
            .checked,
        isTrue,
      );
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'Generate captions…'),
      );
      await tester.pumpAndSettle();
      expect(captionEngineValue(engine, 'On device'), findsOneWidget);
      await pickCaptionEngine(tester, engine, 'Skip');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(captions.mode, LocalCaptionMode.translate);
      await tester.tap(find.byTooltip('Select subtitle'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.ancestor(
          of: find.text('None'),
          matching: find.byType(CheckedPopupMenuItem<String>),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('generated phrase'), findsNothing);
      expect(selected, ['none']);
    },
  );

  testWidgets(
    'missing weights allow dialog recovery; model settings exit fullscreen first',
    (tester) async {
      final player = _Player(), scene = _Scene();
      final playback = _Playback(player, scene);
      await pumpTestWidget(
        tester,
        overrides: [
          playerStateProvider.overrideWith(() => playback),
          localCaptionSettingsProvider.overrideWith(() => _Models(false)),
          localCaptionsProvider.overrideWith(() => _Captions(player)),
        ],
        routes: [
          GoRoute(
            path: '/settings/playback',
            builder: (_, _) => const Text('Model settings route'),
          ),
        ],
        child: Scaffold(
          body: SceneSubtitleMenu(
            controller: _Controller(player),
            scene: scene,
          ),
        ),
      );
      await tester.tap(find.byTooltip('Select subtitle'));
      await tester.pumpAndSettle();
      final disabled = tester.widget<CheckedPopupMenuItem<String>>(
        find.ancestor(
          of: find.text('Generate captions…'),
          matching: find.byType(CheckedPopupMenuItem<String>),
        ),
      );
      expect(disabled.enabled, isTrue);
      expect(find.text('Manage subtitle models'), findsNothing);
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'Generate captions…'),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Apply'))
            .onPressed,
        isNull,
      );
      await tester.ensureVisible(find.text('Manage subtitle models'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manage subtitle models'));
      await tester.pumpAndSettle();
      expect(playback.synchronized, isTrue);
      expect(playback.exited, isTrue);
      expect(find.text('Model settings route'), findsOneWidget);
    },
  );
}
