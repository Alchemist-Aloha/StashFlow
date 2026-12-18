import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../../core/utils/environment.dart' as env;

import 'package:flutter/gestures.dart';

import '../../../../core/presentation/providers/desktop_capabilities_provider.dart';
import '../../../../core/presentation/providers/keybinds_provider.dart';
import '../../../../core/presentation/providers/list_scroll_controller_provider.dart';
import '../../../../core/presentation/providers/layout_settings_provider.dart';
import '../../../../core/tv/android_tv_provider.dart';
import '../../../../core/tv/tv_focus_widgets.dart';
import '../../../../core/tv/tv_key_handler.dart';
import '../../../../core/tv/tv_quick_menu.dart';
import '../../../../core/data/graphql/graphql_client.dart';
import '../../../playback/presentation/providers/video_player_provider.dart';
import '../../../scenes/presentation/providers/scene_list_provider.dart';
import '../../../scenes/presentation/widgets/tiktok_scenes_view.dart';
import '../../../setup/presentation/providers/navigation_tabs_provider.dart';
import '../../../setup/presentation/providers/main_page_orientation_provider.dart';
import '../../../setup/presentation/providers/update_provider.dart';
import '../../../setup/domain/entities/update_info.dart';
import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/presentation/providers/app_language_provider.dart';
import '../../../setup/presentation/widgets/app_language_picker.dart';
import '../../../setup/presentation/widgets/app_update_dialog.dart';
import '../../../playback/presentation/widgets/mini_player.dart';
import '../widgets/tv_navigation_rail.dart';
import '../../../playback/presentation/widgets/global_fullscreen_overlay.dart';

/// Material's maximum destination count for a compact navigation bar.
const _maxCompactDestinations = 5;

class ShellPage extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;
  const ShellPage({required this.navigationShell, super.key});

  @override
  ConsumerState<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends ConsumerState<ShellPage> {
  bool _dialogShown = false;
  bool _selectingDestination = false;
  DateTime? _lastHorizontalSwipeTime;
  static const _horizontalSwipeThreshold = Duration(milliseconds: 500);
  bool? _lastAppliedMainPageGravityOrientation;
  bool _wasVideoFullscreen = false;
  Timer? _deferredStartupTimer;
  Map<ShortcutActivator, VoidCallback> _globalKeyBindings = const {};
  final GlobalKey<TvNavigationRailState> _tvRailKey =
      GlobalKey<TvNavigationRailState>();
  final FocusScopeNode _tvRailFocusScopeNode = FocusScopeNode(
    debugLabel: 'tv_rail_scope',
  );
  final FocusScopeNode _tvContentFocusScopeNode = FocusScopeNode(
    debugLabel: 'tv_content_scope',
  );
  final TvKeyPressTracker _tvBackFallbackTracker = TvKeyPressTracker();
  VoidCallback? _unregisterTvLongBack;
  DateTime? _lastTvRootBackTime;

  bool get _isDesktopPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS);

  bool get _isEditingText {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    return focusContext?.widget is EditableText ||
        focusContext?.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  KeyEventResult _handleGlobalKeyEvent(KeyEvent event) {
    if (_isEditingText) return KeyEventResult.ignored;

    if (ref.read(androidTvModeProvider)) {
      // Allow Escape/GoBack hold in Flutter tests or debug TV preview to fire
      // the same Long-Press Back handler as MainActivity.kt.
      final button = classifyTvRemoteKey(event.logicalKey);
      if (button == TvRemoteButton.back &&
          (kDebugMode ||
              env.isTestMode ||
              kIsWeb ||
              defaultTargetPlatform != TargetPlatform.android)) {
        final backResult = _tvBackFallbackTracker.handleKeyEvent(event, {
          TvRemoteButton.back: TvButtonBinding(
            onShortPress: () {
              unawaited(
                GoRouter.of(context).backButtonDispatcher
                    .invokeCallback(Future<bool>.value(false)),
              );
            },
            onLongPress: AndroidTvPlatform.dispatchLongBack,
          ),
        });
        if (backResult == KeyEventResult.handled) return backResult;
      }

      // Dead-focus recovery on TV: if a directional D-pad press arrives when no
      // widget inside the active shell holds focus (e.g. after refresh), focus
      // the content pane or rail so the remote never feels stuck.
      if (event is KeyDownEvent &&
          (button == TvRemoteButton.up ||
              button == TvRemoteButton.down ||
              button == TvRemoteButton.left ||
              button == TvRemoteButton.right)) {
        final primary = FocusManager.instance.primaryFocus;
        final isRootOnly =
            primary == null || primary == FocusManager.instance.rootScope;
        if (isRootOnly &&
            mounted &&
            (ModalRoute.of(context)?.isCurrent ?? true)) {
          _focusTvContent();
          return KeyEventResult.handled;
        }
      }
      return KeyEventResult.ignored;
    }

    return dispatchKeybindEvent(event, _globalKeyBindings);
  }

  void _focusTvRail() {
    _tvRailKey.currentState?.focusSelectedDestination();
  }

  void _focusTvContent() {
    if (_tvContentFocusScopeNode.canRequestFocus) {
      _tvContentFocusScopeNode.requestFocus();
    }
  }

  bool _handleShellTvLongBack() {
    if (!mounted) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;

    final activeSceneId = ref.read(
      playerStateProvider.select((s) => s.activeScene?.id),
    );
    unawaited(
      showTvQuickMenu(
        context,
        title: context.l10n.tv_quick_menu,
        hintText: context.l10n.tv_quick_menu_hint,
        actions: [
          TvQuickAction(
            icon: Icons.menu_rounded,
            label: context.l10n.tv_navigation_menu,
            onSelected: _focusTvRail,
          ),
          if (activeSceneId != null)
            TvQuickAction(
              icon: Icons.play_circle_outline_rounded,
              label: context.l10n.tv_now_playing,
              highlighted: true,
              onSelected: () =>
                  unawaited(context.push('/scenes/scene/$activeSceneId')),
            ),
          TvQuickAction(
            icon: Icons.construction,
            label: context.l10n.tools,
            onSelected: () => unawaited(context.push('/tools')),
          ),
          TvQuickAction(
            icon: Icons.settings,
            label: context.l10n.common_settings,
            onSelected: () => unawaited(context.push('/settings')),
          ),
        ],
      ),
    );
    return true;
  }

  List<DeviceOrientation> _mainPageOrientations(bool allowGravity) {
    if (allowGravity) {
      return [
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ];
    }
    return [DeviceOrientation.portraitUp];
  }

  void _syncMainPageOrientations({
    required bool allowGravity,
    required bool isVideoFullScreen,
    required bool isAndroidTv,
  }) {
    if (_isDesktopPlatform || kIsWeb || isAndroidTv) return;

    if (isVideoFullScreen) {
      _wasVideoFullscreen = true;
      return;
    }

    final shouldApply =
        _wasVideoFullscreen ||
        _lastAppliedMainPageGravityOrientation != allowGravity;
    if (!shouldApply) return;

    _wasVideoFullscreen = false;
    _lastAppliedMainPageGravityOrientation = allowGravity;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        SystemChrome.setPreferredOrientations(
          _mainPageOrientations(allowGravity),
        ),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_handleGlobalKeyEvent);
    if (ref.read(androidTvModeProvider)) {
      _unregisterTvLongBack = AndroidTvPlatform.registerLongBackHandler(
        _handleShellTvLongBack,
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_checkServerConfiguration());
      // Defer non-critical startup checks off the first frame.
      _deferredStartupTimer = Timer(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        // Release the check after startup so Support can fetch independently.
        late final ProviderSubscription<AsyncValue<UpdateInfo?>> check;
        check = ref.listenManual(startupUpdateCheckProvider, (_, next) {
          if (next.isLoading) return;
          final info = next.value;
          if (info != null && info.isUpdateAvailable && mounted) {
            _showUpdateDialog(info);
          }
          check.close();
        });
      });
    });
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_handleGlobalKeyEvent);
    _unregisterTvLongBack?.call();
    _tvBackFallbackTracker.dispose();
    _tvRailFocusScopeNode.dispose();
    _tvContentFocusScopeNode.dispose();
    _deferredStartupTimer?.cancel();
    super.dispose();
  }

  void _showUpdateDialog(UpdateInfo updateInfo) {
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AppUpdateDialog(updateInfo: updateInfo),
      ),
    );
    ref.read(startupUpdateCheckProvider.notifier).markShown(updateInfo);
  }

  Future<void> _checkServerConfiguration() async {
    if (env.isTestMode) return;
    final serverUrl = ref.read(serverUrlProvider);
    if (serverUrl.isEmpty && !_dialogShown && mounted) {
      _dialogShown = true;
      // First launch: let the user pick a language before the setup prompt.
      final languageChosen = ref
          .read(sharedPreferencesProvider)
          .containsKey(appLanguagePreferenceKey);
      if (!languageChosen) await showAppLanguagePicker(context, ref);
      if (!mounted) return;
      unawaited(
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (context) => TvModalFocusTrap(
            child: AlertDialog(
              title: Text(context.l10n.common_setup_required),
              content: Text(context.l10n.to_get_started_configure_stash_server),
              actions: [
                TextButton(
                  autofocus: AndroidTvScope.of(context),
                  onPressed: () {
                    Navigator.pop(context);
                    unawaited(context.push('/settings/server'));
                  },
                  child: Text(context.l10n.common_configure_now),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  String? _extractSceneIdFromPath(String path) {
    if (path.startsWith('/scenes/scene/')) {
      final segments = Uri.parse(path).pathSegments;
      return segments.length >= 3 ? segments[2] : null;
    }
    if (path.startsWith('/scene/')) {
      final segments = Uri.parse(path).pathSegments;
      return segments.length >= 2 ? segments[1] : null;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(playerStateProvider.select((s) => s.navigationReplacementPath), (
      previous,
      path,
    ) {
      if (path == null || !mounted) return;
      // Only swap the details page itself; a page covering it (image viewer,
      // scene editor, ...) stays put while the next scene plays behind it.
      final top = Uri.parse(GoRouter.of(context).state.uri.path).pathSegments;
      final onSceneDetails =
          (top.length == 3 && top[0] == 'scenes' && top[1] == 'scene') ||
          (top.length == 2 && top[0] == 'scene');
      if (onSceneDetails) context.pushReplacement(path);
    });

    final navigationShell = widget.navigationShell;
    final currentPath = GoRouterState.of(context).uri.path;
    // Select only what the shell reads so play/pause/buffering ticks skip it.
    final activeSceneId = ref.watch(
      playerStateProvider.select((s) => s.activeScene?.id),
    );
    final isPlayerFullScreen = ref.watch(
      playerStateProvider.select((s) => s.isFullScreen),
    );
    final pathSceneId = _extractSceneIdFromPath(currentPath);
    final isTiktokFullScreen = ref.watch(fullScreenModeProvider);
    final allowMainPageGravityOrientation = ref.watch(
      mainPageGravityOrientationProvider,
    );

    final isAndroidTv = ref.watch(androidTvModeProvider);
    if (isAndroidTv) {
      ref.listen<bool>(playerStateProvider.select((s) => s.isFullScreen), (
        previous,
        next,
      ) {
        if (previous == true && !next && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _focusTvContent();
          });
        }
      });
    }

    final isVideoFullScreen = isPlayerFullScreen || isTiktokFullScreen;
    _syncMainPageOrientations(
      allowGravity: allowMainPageGravityOrientation,
      isVideoFullScreen: isVideoFullScreen,
      isAndroidTv: isAndroidTv,
    );

    // Consider we are in fullscreen if the provider says so, OR if we are on a known fullscreen path.
    // This provides a more immediate UI response during route transitions.
    final isFullscreenPath =
        currentPath.contains('/image/') ||
        currentPath.contains('/images/') ||
        currentPath.startsWith('/image/') ||
        currentPath.startsWith('/images/');

    final isFullScreen =
        isPlayerFullScreen || isTiktokFullScreen || isFullscreenPath;
    final isTiktokLayout = ref.watch(sceneTiktokLayoutProvider);
    final isMobile = !isAndroidTv && Responsive.isMobile(context);

    final allTabs = ref.watch(navigationTabsProvider);
    final visibleTabs = allTabs.where((t) => t.visible).toList();

    // Map branch index to UI index for the NavigationBar/Rail
    final branchToUiMap = <int, int>{};
    for (var i = 0; i < visibleTabs.length; i++) {
      final branchIndex = visibleTabs[i].type.index;
      branchToUiMap[branchIndex] = i;
    }

    final currentUiIndex =
        branchToUiMap[navigationShell.currentIndex] ??
        (navigationShell.currentIndex == NavigationTabType.images.index
            ? branchToUiMap[NavigationTabType.galleries.index]
            : navigationShell.currentIndex == NavigationTabType.markers.index
            ? branchToUiMap[NavigationTabType.scenes.index]
            : null) ??
        0;

    final hiddenListParent = switch (currentPath) {
      '/scenes/markers'
          when !branchToUiMap.containsKey(NavigationTabType.markers.index) =>
        '/scenes',
      '/galleries/images'
          when !branchToUiMap.containsKey(NavigationTabType.images.index) =>
        '/galleries',
      _ => null,
    };

    final onScenesPage = currentPath == '/scenes';

    final hideMiniPlayer =
        (activeSceneId != null &&
            pathSceneId != null &&
            activeSceneId == pathSceneId) ||
        isFullScreen ||
        (isTiktokLayout && onScenesPage);

    Future<void> onDestinationSelected(int uiIndex) async {
      if (_selectingDestination) return;
      _selectingDestination = true;
      try {
        final tab = visibleTabs[uiIndex];
        final branchIndex = tab.type.index;
        final router = GoRouter.of(context);
        final ownRoutes = RouteBase.routesRecursively(
          navigationShell.route.branches[navigationShell.currentIndex].routes,
        ).toSet();
        var poppedForeignPages = false;
        while (true) {
          final config = router.routerDelegate.currentConfiguration;
          final last = config.lastOrNull;
          if (last is! ImperativeRouteMatch || ownRoutes.contains(last.route)) {
            break;
          }
          if (!router.canPop()) return;
          final expected = config.remove(last);
          if (!await router.routerDelegate.popRoute()) return;
          // Reconcile the nested Navigator, then its NavigationNotification
          // pop guard, before attempting to pop the parent shell.
          await WidgetsBinding.instance.endOfFrame;
          await WidgetsBinding.instance.endOfFrame;
          if (!mounted ||
              router.routerDelegate.currentConfiguration != expected) {
            return; // A pop was vetoed, or another navigation took over.
          }
          poppedForeignPages = true;
        }
        if (branchIndex == navigationShell.currentIndex && poppedForeignPages) {
          return;
        }

        if (branchIndex == navigationShell.currentIndex) {
          switch (tab.type) {
            case NavigationTabType.scenes:
              final isTiktokLayout = ref.read(sceneTiktokLayoutProvider);
              if (!isTiktokLayout) {
                ref
                    .read(
                      listScrollControllerProvider(ListScrollTarget.scene)
                          .notifier,
                    )
                    .scrollToTop();
              }
              break;
            case NavigationTabType.performers:
              ref
                  .read(
                    listScrollControllerProvider(ListScrollTarget.performer)
                        .notifier,
                  )
                  .scrollToTop();
              break;
            case NavigationTabType.studios:
              ref
                  .read(
                    listScrollControllerProvider(ListScrollTarget.studio)
                        .notifier,
                  )
                  .scrollToTop();
              break;
            case NavigationTabType.tags:
              ref
                  .read(
                    listScrollControllerProvider(ListScrollTarget.tag).notifier,
                  )
                  .scrollToTop();
              break;
            case NavigationTabType.galleries:
              ref
                  .read(
                    listScrollControllerProvider(ListScrollTarget.gallery)
                        .notifier,
                  )
                  .scrollToTop();
              break;
            case NavigationTabType.images:
              ref
                  .read(
                    listScrollControllerProvider(ListScrollTarget.image)
                        .notifier,
                  )
                  .scrollToTop();
              break;
            case NavigationTabType.markers:
              ref
                  .read(
                    listScrollControllerProvider(ListScrollTarget.marker)
                        .notifier,
                  )
                  .scrollToTop();
              break;
            case NavigationTabType.groups:
              break;
          }
        }
        navigationShell.goBranch(
          branchIndex,
          initialLocation: branchIndex == navigationShell.currentIndex,
        );
      } finally {
        _selectingDestination = false;
      }
    }

    // Material's compact bar holds at most five destinations; beyond that the
    // first four stay direct and the rest move behind a trailing More item.
    final overflowStart = visibleTabs.length > _maxCompactDestinations
        ? _maxCompactDestinations - 1
        : visibleTabs.length;
    final overflowTabs = visibleTabs.sublist(overflowStart);
    final navigationDestinations = [
      for (final t in visibleTabs.take(overflowStart))
        NavigationDestination(
          icon: Icon(t.type.icon),
          label: t.type.localizedLabel(context),
        ),
      if (overflowTabs.isNotEmpty)
        NavigationDestination(
          key: const Key('compact_navigation_more'),
          icon: const Icon(Icons.more_horiz_rounded),
          label: context.l10n.common_more,
        ),
    ];

    Future<void> onCompactDestinationSelected(int barIndex) async {
      if (barIndex < overflowStart) return onDestinationSelected(barIndex);
      final selected = await showModalBottomSheet<int>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (var i = 0; i < overflowTabs.length; i++)
                ListTile(
                  leading: Icon(overflowTabs[i].type.icon),
                  title: Text(overflowTabs[i].type.localizedLabel(context)),
                  selected: overflowStart + i == currentUiIndex,
                  onTap: () => Navigator.pop(sheetContext, overflowStart + i),
                ),
            ],
          ),
        ),
      );
      if (selected != null && mounted) await onDestinationSelected(selected);
    }

    final navigationRailDestinations = visibleTabs
        .map(
          (t) => NavigationRailDestination(
            icon: Icon(t.type.icon),
            label: Text(t.type.localizedLabel(context)),
          ),
        )
        .toList();

    // The mini player floats over the library instead of pushing it: content
    // runs behind the frosted band (that is what its blur is for) and pages
    // reserve the band's height as bottom inset through the media query, so
    // nothing ends up permanently hidden under the glass.
    final miniPlayerVisible =
        !isAndroidTv && !hideMiniPlayer && activeSceneId != null;
    final isPlaying = isAndroidTv
        ? ref.watch(playerStateProvider.select((s) => s.isPlaying))
        : false;
    final bottomOffset =
        !isFullScreen &&
            !isAndroidTv &&
            ref.watch(miniPlayerBottomSpacerEnabledProvider)
        ? ref.watch(miniPlayerBottomOffsetProvider)
        : 0.0;
    // Keep all bottom actions clear of the taskbar, even without active playback.
    final floatingBottomInset =
        bottomOffset + (miniPlayerVisible ? MiniPlayer.height : 0.0);

    // Share one BackdropGroup across the active tab's frosted chrome (app bar,
    // floating action pill) and the mini player; floatingBottomInset keeps them
    // non-overlapping so all three reuse a single backdrop readback per frame.
    Widget bodyContent = BackdropGroup(
      child: Stack(
        children: [
          Positioned.fill(
            child: Builder(
              builder: (bodyContext) {
                // The scaffold has already consumed the system bottom inset in
                // its navigation bar. Keep both inset fields in sync: Scaffold's
                // floating-action-button location uses viewPadding for its safe
                // bottom margin, while it replaces padding.bottom with viewInsets.
                final mediaQuery = MediaQuery.of(bodyContext);
                return MediaQuery(
                  data: floatingBottomInset > 0
                      ? mediaQuery.copyWith(
                          padding: mediaQuery.padding.copyWith(
                            bottom:
                                mediaQuery.padding.bottom + floatingBottomInset,
                          ),
                          viewPadding: mediaQuery.viewPadding.copyWith(
                            bottom:
                                mediaQuery.viewPadding.bottom +
                                floatingBottomInset,
                          ),
                        )
                      : mediaQuery,
                  child: RepaintBoundary(child: navigationShell),
                );
              },
            ),
          ),
          if (miniPlayerVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomOffset,
              child: const MiniPlayer(),
            ),
        ],
      ),
    );

    final openNowPlaying = activeSceneId == null
        ? null
        : () => unawaited(context.push('/scenes/scene/$activeSceneId'));

    if (isAndroidTv && !isFullScreen) {
      bodyContent = Padding(
        key: const Key('tv_overscan_padding'),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            TvNavigationRail(
              key: _tvRailKey,
              visibleTabs: visibleTabs,
              selectedIndex: currentUiIndex,
              focusScopeNode: _tvRailFocusScopeNode,
              activeSceneId: activeSceneId,
              isPlaying: isPlaying,
              onOpenNowPlaying: openNowPlaying,
              onDestinationSelected: (uiIndex) {
                final switchingTab = uiIndex != currentUiIndex;
                unawaited(
                  onDestinationSelected(uiIndex).then((_) {
                    if (mounted && switchingTab) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _focusTvContent();
                      });
                    }
                  }),
                );
              },
              onLongConfirmSelected: () =>
                  unawaited(onDestinationSelected(currentUiIndex)),
              onMoveRight: _focusTvContent,
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(
              child: FocusScope(
                node: _tvContentFocusScopeNode,
                autofocus: true,
                onKeyEvent: (node, event) {
                  if (isTvEditingText()) return KeyEventResult.ignored;
                  if (event is KeyDownEvent &&
                      classifyTvRemoteKey(event.logicalKey) ==
                          TvRemoteButton.left) {
                    final primary = FocusManager.instance.primaryFocus;
                    if (primary != null &&
                        !primary.focusInDirection(TraversalDirection.left)) {
                      _focusTvRail();
                      return KeyEventResult.handled;
                    }
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: bodyContent,
              ),
            ),
          ],
        ),
      );
    } else if (!isMobile && !isFullScreen) {
      bodyContent = Row(
        children: [
          NavigationRail(
            selectedIndex: currentUiIndex,
            onDestinationSelected: onDestinationSelected,
            labelType: NavigationRailLabelType.selected,
            useIndicator: true,
            destinations: navigationRailDestinations,
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: bodyContent),
        ],
      );
    }

    if (isAndroidTv) {
      bodyContent = TvShellController(
        focusNavigationRail: _focusTvRail,
        focusContent: _focusTvContent,
        openNowPlaying: openNowPlaying,
        child: bodyContent,
      );
    }

    bodyContent = Stack(
      children: [
        Positioned.fill(
          child: ExcludeFocus(
            excluding: isAndroidTv && isPlayerFullScreen,
            child: bodyContent,
          ),
        ),
        const Positioned.fill(child: GlobalFullscreenOverlay()),
      ],
    );

    if (ref.watch(desktopCapabilitiesProvider)) {
      final Map<ShortcutActivator, VoidCallback> bindings = {};
      final keybinds = ref.watch(keybindsProvider);

      const tabIndexes = {
        KeybindAction.tab1: 0,
        KeybindAction.tab2: 1,
        KeybindAction.tab3: 2,
        KeybindAction.tab4: 3,
        KeybindAction.tab5: 4,
        KeybindAction.tab6: 5,
        KeybindAction.tab7: 6,
        KeybindAction.tab8: 7,
        KeybindAction.tab9: 8,
      };

      for (final entry in keybinds.binds.entries) {
        if (entry.key.context != KeybindContext.global) continue;

        VoidCallback? callback;
        final tabIndex = tabIndexes[entry.key];
        if (tabIndex != null) {
          if (tabIndex < visibleTabs.length) {
            callback = () => onDestinationSelected(tabIndex);
          }
        } else {
          switch (entry.key) {
            case KeybindAction.back:
              callback = () {
                if (context.canPop()) context.pop();
              };
              break;
            case KeybindAction.nextTab:
              if (visibleTabs.isNotEmpty) {
                callback = () => onDestinationSelected(
                  (currentUiIndex + 1) % visibleTabs.length,
                );
              }
              break;
            case KeybindAction.previousTab:
              if (visibleTabs.isNotEmpty) {
                callback = () => onDestinationSelected(
                  (currentUiIndex - 1 + visibleTabs.length) %
                      visibleTabs.length,
                );
              }
              break;
            default:
              break;
          }
        }

        if (callback != null) {
          bindings[entry.value.toActivator()] = callback;
        }
      }

      _globalKeyBindings = bindings;
      bodyContent = Focus(autofocus: true, child: bodyContent);
    }

    final isDesktop = ref.watch(desktopCapabilitiesProvider);

    return PopScope(
      canPop: !isFullScreen && hiddenListParent == null && !isAndroidTv,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && isFullScreen) {
          if (isAndroidTv && AndroidTvPlatform.dispatchBackInterceptor()) {
            return;
          }
          // Back gesture was blocked because canPop=false in fullscreen mode.
          // Exit fullscreen instead of navigating back.
          if (isPlayerFullScreen) {
            final notifier = ref.read(playerStateProvider.notifier);
            notifier.syncBackgroundToActiveScene(context);
            notifier.requestExitFullscreen();
          } else if (isTiktokFullScreen) {
            ref.read(fullScreenModeProvider.notifier).set(false);
          }
        } else if (!didPop && hiddenListParent != null) {
          context.go(hiddenListParent);
        } else if (!didPop && isAndroidTv) {
          if (context.canPop()) {
            context.pop();
            return;
          }
          if (!_tvRailFocusScopeNode.hasFocus) {
            _focusTvRail();
            return;
          }
          final now = DateTime.now();
          if (_lastTvRootBackTime == null ||
              now.difference(_lastTvRootBackTime!) >
                  const Duration(seconds: 2)) {
            _lastTvRootBackTime = now;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(context.l10n.tv_press_back_again_to_exit),
                  duration: const Duration(seconds: 2),
                ),
              );
          } else {
            unawaited(SystemNavigator.pop());
          }
        }
      },
      child: Scaffold(
        body: Listener(
          onPointerSignal: (pointerSignal) {
            if (isDesktop && pointerSignal is PointerScrollEvent) {
              if (pointerSignal.scrollDelta.dx.abs() > 30) {
                final now = DateTime.now();
                if (_lastHorizontalSwipeTime == null ||
                    now.difference(_lastHorizontalSwipeTime!) >
                        _horizontalSwipeThreshold) {
                  if (pointerSignal.scrollDelta.dx < -30) {
                    // Swipe Right (negative dx) -> Go Back
                    if (context.canPop()) {
                      _lastHorizontalSwipeTime = now;
                      context.pop();
                    }
                  } else if (pointerSignal.scrollDelta.dx > 30) {
                    // Swipe Left (positive dx) -> Go Forward (if possible)
                    // GoRouter doesn't have a simple goForward,
                    // but we can at least support Back for now as it's most expected.
                  }
                }
              }
            }
          },
          child: bodyContent,
        ),
        bottomNavigationBar: (isFullScreen || !isMobile)
            ? null
            : SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: visibleTabs.length == 1
                          ? ListTile(
                              leading: Icon(visibleTabs.single.type.icon),
                              title: Text(
                                visibleTabs.single.type.localizedLabel(context),
                              ),
                              onTap: () => onDestinationSelected(0),
                            )
                          : NavigationBar(
                              selectedIndex: math.min(
                                currentUiIndex,
                                overflowStart,
                              ),
                              destinations: navigationDestinations,
                              onDestinationSelected:
                                  onCompactDestinationSelected,
                              labelBehavior:
                                  NavigationDestinationLabelBehavior.alwaysShow,
                              height: 72,
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
