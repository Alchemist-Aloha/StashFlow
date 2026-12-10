import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/tv/android_tv_provider.dart';
import 'package:stash_app_flutter/core/tv/tv_focus_widgets.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/pages/scene_details_page.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../../../helpers/test_helpers.dart';

final _details = List.filled(
  40,
  'Long details text that wraps across many lines on a TV screen.',
).join(' ');

Scene _scene() => Scene(
  id: 'tv',
  title: 'TV Scene',
  details: _details,
  date: DateTime(2024, 1, 1),
  rating100: null,
  oCounter: 0,
  organized: false,
  interactive: false,
  resumeTime: 0,
  playCount: 0,
  playDuration: 0,
  files: const [],
  paths: const ScenePaths(
    screenshot: null,
    preview: null,
    stream: 'http://example.com/tv.mp4',
  ),
  urls: const [],
  studioId: null,
  studioName: null,
  studioImagePath: null,
  performerIds: const ['p1', 'p2'],
  performerNames: const ['Performer One', 'Performer Two'],
  performerImagePaths: const [null, null],
  // Enough tags that the related-sections column scrolls.
  tagIds: [for (var i = 0; i < 30; i++) 't$i'],
  tagNames: [for (var i = 0; i < 30; i++) 'Tag number $i'],
);

Future<void> _pumpTvSceneDetails(WidgetTester tester) async {
  tester.view.physicalSize = const Size(960, 540);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repo = MockGraphQLSceneRepository()..withData([_scene()]);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const SceneDetailsPage(sceneId: 'tv'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sceneRepositoryProvider.overrideWithValue(repo),
        androidTvModeProvider.overrideWithValue(true),
      ],
      child: AndroidTvScope(
        isAndroidTv: true,
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.buildTheme(
            Brightness.dark,
            Colors.teal,
            isAndroidTv: true,
          ),
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool _focusedWithin(WidgetTester tester, Finder finder) {
  final primary = FocusManager.instance.primaryFocus?.context;
  if (primary == null) return false;
  final targets = finder.evaluate().toSet();
  var found = false;
  primary.visitAncestorElements((element) {
    found = targets.contains(element);
    return !found;
  });
  return found || targets.contains(primary);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Down from the inline video reaches the scene actions', (
    tester,
  ) async {
    await _pumpTvSceneDetails(tester);

    final video = find.byKey(const Key('tv_inline_video_focus'));
    final actions = find.byKey(const Key('scene_action_buttons'));
    expect(_focusedWithin(tester, video), isTrue);
    for (var i = 0; i < 4 && !_focusedWithin(tester, actions); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(_focusedWithin(tester, actions), isTrue);
  });

  testWidgets('Right from the inline video enters the related column', (
    tester,
  ) async {
    await _pumpTvSceneDetails(tester);

    final video = find.byKey(const Key('tv_inline_video_focus'));
    final related = find.ancestor(
      of: find.text('Tag number 0'),
      matching: find.byType(Scrollable),
    );
    expect(_focusedWithin(tester, video), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_focusedWithin(tester, related), isTrue);
  });

  testWidgets('Down from the tags reaches the performer rows', (tester) async {
    await _pumpTvSceneDetails(tester);

    final firstTag = find.text('Tag number 0');
    await tester.ensureVisible(firstTag);
    Focus.of(tester.element(firstTag)).requestFocus();
    await tester.pumpAndSettle();
    // Collapsed chips clipped below the visible rows take no focus.
    expect(
      Focus.of(tester.element(find.text('Tag number 5'))).canRequestFocus,
      isFalse,
    );

    final performerTile = find.ancestor(
      of: find.textContaining('Performer One'),
      matching: find.byType(ListTile),
    );
    for (var i = 0; i < 12; i++) {
      if (_focusedWithin(tester, performerTile)) break;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(_focusedWithin(tester, performerTile), isTrue);
  });

  testWidgets('details text takes focus and scrolls to its end', (
    tester,
  ) async {
    await _pumpTvSceneDetails(tester);

    final block = find.byType(TvReadableBlock);
    final scrollable = find
        .ancestor(of: block, matching: find.byType(Scrollable))
        .first;
    ScrollPosition position() =>
        tester.state<ScrollableState>(scrollable).position;

    for (var i = 0; i < 12; i++) {
      if (_focusedWithin(tester, block)) break;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(_focusedWithin(tester, block), isTrue);

    // Confirm expands the clamped text; Down then scrolls while focus stays.
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    final before = position().pixels;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(position().pixels, greaterThan(before));
    expect(_focusedWithin(tester, block), isTrue);

    for (var i = 0; i < 20 && _focusedWithin(tester, block); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    final blockBox = tester.renderObject<RenderBox>(block);
    final viewportBox = tester.renderObject<RenderBox>(scrollable);
    final blockBottom = blockBox
        .localToGlobal(Offset(0, blockBox.size.height))
        .dy;
    final viewportBottom = viewportBox
        .localToGlobal(Offset(0, viewportBox.size.height))
        .dy;
    // Focus only left the block once its last line was on screen.
    expect(blockBottom, lessThanOrEqualTo(viewportBottom + 1));
  });
}
