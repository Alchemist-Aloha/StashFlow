import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../setup/presentation/providers/navigation_tabs_provider.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:go_router/go_router.dart';

import '../../scenes/domain/entities/scene.dart';
import '../../scenes/presentation/pages/scenes_page.dart';
import '../../scenes/presentation/pages/scene_deduplication_page.dart';
import '../../scenes/presentation/pages/scene_details_page.dart';
import '../../scenes/presentation/pages/scene_edit_page.dart';
import '../../scenes/presentation/pages/entity_media_grid_page.dart';
import '../../scenes/presentation/pages/scene_markers_page.dart';
import '../../scenes/presentation/pages/scene_tagger_page.dart';
import '../../scenes/presentation/providers/entity_media_filter_scope.dart';
import '../../scenes/presentation/scene_navigation.dart';
import '../../performers/domain/entities/performer.dart';
import '../../performers/presentation/pages/performers_page.dart';
import '../../performers/presentation/pages/performer_details_page.dart';
import '../../performers/presentation/pages/performer_edit_page.dart';
import '../../studios/domain/entities/studio.dart';
import '../../studios/presentation/pages/studios_page.dart';
import '../../studios/presentation/pages/studio_details_page.dart';
import '../../studios/presentation/pages/studio_edit_page.dart';
import '../../tags/presentation/pages/tags_page.dart';
import '../../tags/presentation/pages/tag_details_page.dart';
import '../../images/presentation/pages/images_page.dart';
import '../../images/presentation/providers/image_browser_context.dart';
import '../../images/presentation/widgets/image_browser_scope.dart';
import '../../images/presentation/pages/image_fullscreen_page.dart';
import '../../galleries/presentation/pages/entity_gallery_grid_page.dart';
import '../../galleries/presentation/pages/galleries_page.dart';
import '../../galleries/presentation/pages/gallery_details_page.dart';
import '../../galleries/presentation/providers/entity_gallery_filter_scope.dart';
import '../../groups/presentation/pages/group_details_page.dart';
import '../../groups/presentation/pages/groups_page.dart';
import '../../setup/presentation/pages/settings/settings_hub_page.dart';
import '../../setup/presentation/pages/settings/server_settings_page.dart';
import '../../setup/presentation/pages/settings/playback_settings_page.dart';
import '../../setup/presentation/pages/settings/appearance_settings_page.dart';
import '../../setup/presentation/pages/settings/interface_settings_page.dart';
import '../../setup/presentation/pages/settings/navigation_customization_page.dart';
import '../../setup/presentation/pages/settings/detail_strips_customization_page.dart';
import '../../setup/presentation/pages/settings/player_controls_customization_page.dart';
import '../../setup/presentation/pages/settings/support_settings_page.dart';
import '../../setup/presentation/pages/settings/developer_settings_page.dart';
import '../../setup/presentation/pages/settings/keybind_settings_page.dart';
import '../../setup/presentation/pages/settings/storage_settings_page.dart';
import '../../setup/presentation/pages/settings/security_settings_page.dart';
import '../../setup/presentation/pages/debug_log_viewer_page.dart';
import '../../setup/presentation/pages/server_error_logs_page.dart';
import '../../tools/presentation/pages/tools_page.dart';
import '../../tools/presentation/pages/library_task_page.dart';
import '../../tools/domain/library_task.dart';
import 'shell_page.dart';

part 'router.g.dart';

RouteBase _galleryBrowserRoute(String path, String prefix) =>
    _scopedImageBrowserRoute(
      path: path,
      browser: (state) => ImageBrowserContext.gallery(
        state.pathParameters['id']!,
        path: '$prefix/${Uri.encodeComponent(state.pathParameters['id']!)}',
      ),
      builder: (context, state) =>
          GalleryDetailsPage(galleryId: state.pathParameters['id']!),
    );

RouteBase _scopedImageBrowserRoute({
  required String path,
  required ImageBrowserContext Function(GoRouterState) browser,
  required GoRouterWidgetBuilder builder,
}) => ShellRoute(
  // Include pageless sheets in the parent route's predictive Back guard.
  // GoRouter already delegates ordinary Back to the nested Navigator.
  builder: (context, state, child) => NavigatorPopHandler(
    child: ImageBrowserScope(browser: browser(state), child: child),
  ),
  routes: [
    GoRoute(
      path: path,
      builder: builder,
      routes: [
        GoRoute(
          path: 'image/:imageId',
          builder: (context, state) =>
              ImageFullscreenPage(imageId: state.pathParameters['imageId']!),
        ),
      ],
    ),
  ],
);

/// The entity a list already loaded, when it opened this page.
T? _listCopy<T extends Object>(GoRouterState state) => switch (state.extra) {
  final T copy => copy,
  _ => null,
};

GoRoute _sceneEditRoute() => GoRoute(
  path: 'edit',
  builder: (context, state) {
    final extra = state.extra;
    if (extra is Scene) {
      return SceneEditPage(scene: extra);
    }
    return SceneDetailsPage(
      sceneId: state.pathParameters['id']!,
      autoPlayOnMount: state.extra is bool ? state.extra as bool : false,
    );
  },
);

GoRoute _performerEditRoute() => GoRoute(
  path: 'edit',
  builder: (context, state) {
    final extra = state.extra;
    if (extra is Performer) {
      return PerformerEditPage(performer: extra);
    }
    return PerformerDetailsPage(
      performerId: state.pathParameters['id']!,
      listCopy: _listCopy(state),
    );
  },
);

/// Folder paths contain slashes, so the folder is a query parameter.
GoRoute _folderMediaRoute(String path) => GoRoute(
  path: path,
  builder: (context, state) => EntityMediaGridPage(
    entityId: state.uri.queryParameters['path'] ?? '',
    filterKind: EntityMediaFilterKind.folder,
  ),
);

GoRoute _studioEditRoute() => GoRoute(
  path: 'edit',
  builder: (context, state) {
    final extra = state.extra;
    if (extra is Studio) {
      return StudioEditPage(studio: extra);
    }
    return StudioDetailsPage(
      studioId: state.pathParameters['id']!,
      listCopy: _listCopy(state),
    );
  },
);

/// Keeps pages opened above the tab shell, such as a scene from Tools, there.
///
/// Pushing a tab route from such a page would add the shell a second time and
/// break on its duplicate keys, so pushes use the page's top-level route.
class AppRouter extends GoRouter {
  AppRouter({required List<RouteBase> routes, super.initialLocation})
    : super.routingConfig(
        routingConfig: ValueNotifier(RoutingConfig(routes: routes)),
      );

  static final _tabPage = RegExp(
    '^/(?:scenes/(?=scene/|folder/)|performers/(?=performer/)|studios/(?=studio/)'
    '|tags/(?=tag/)|groups/(?=group/)|galleries/(?=gallery/))',
  );
  static final _borrowedGallery = RegExp('^/galleries/from/[^/]+/');
  static final _tabImage = RegExp('^/galleries/images/');

  String _aboveShell(String location) {
    final matches = routerDelegate.currentConfiguration.matches;
    bool isTabShell(RouteMatchBase match) => match.route is StatefulShellRoute;
    if (matches.isEmpty ||
        isTabShell(matches.last) ||
        !matches.any(isTabShell)) {
      return location;
    }
    return location
        .replaceFirst(_tabPage, '/')
        .replaceFirst(_borrowedGallery, '/gallery/')
        .replaceFirst(_tabImage, '/image/');
  }

  @override
  Future<T?> push<T extends Object?>(String location, {Object? extra}) =>
      super.push<T>(_aboveShell(location), extra: extra);

  @override
  Future<T?> pushReplacement<T extends Object?>(
    String location, {
    Object? extra,
  }) => super.pushReplacement<T>(_aboveShell(location), extra: extra);
}

/// Central application router defined using GoRouter and Riverpod.
///
/// This provider creates a [GoRouter] instance that handles:
/// 1. Tab-based navigation via [StatefulShellRoute].
/// 2. Deep linking to scenes, performers, studios, and tags.
/// 3. Scoped gallery and image browsing sessions.
///
/// The provider owns the router's lifetime; preference changes must not recreate it.
@riverpod
GoRouter router(Ref ref) {
  final router = AppRouter(
    initialLocation: '/scenes',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellPage(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/scenes',
                builder: (context, state) => const ScenesPage(),
                routes: [
                  GoRoute(
                    path: 'scene/:id',
                    pageBuilder: (context, state) => CustomTransitionPage(
                      key: state.pageKey,
                      child: SceneDetailsPage(
                        sceneId: state.pathParameters['id']!,
                        autoPlayOnMount: state.extra is bool
                            ? state.extra as bool
                            : false,
                        startPosition: SceneNavigation.startPositionOf(
                          state.uri,
                        ),
                      ),
                      transitionsBuilder: (
                        context,
                        animation,
                        secondaryAnimation,
                        child,
                      ) => FadeTransition(opacity: animation, child: child),
                    ),
                    routes: [_sceneEditRoute()],
                  ),
                  _folderMediaRoute('folder/media'),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/performers',
                builder: (context, state) => const PerformersPage(),
                routes: [
                  GoRoute(
                    path: 'performer/:id',
                    builder: (context, state) => PerformerDetailsPage(
                      performerId: state.pathParameters['id']!,
                      listCopy: _listCopy(state),
                    ),
                    routes: [
                      _performerEditRoute(),
                      GoRoute(
                        path: 'media',
                        builder: (context, state) => EntityMediaGridPage(
                          entityId: state.pathParameters['id']!,
                          filterKind: EntityMediaFilterKind.performer,
                        ),
                      ),
                      GoRoute(
                        path: 'galleries',
                        builder: (context, state) => EntityGalleryGridPage(
                          entityId: state.pathParameters['id']!,
                          filterKind: EntityGalleryFilterKind.performer,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/studios',
                builder: (context, state) => const StudiosPage(),
                routes: [
                  GoRoute(
                    path: 'studio/:id',
                    builder: (context, state) => StudioDetailsPage(
                      studioId: state.pathParameters['id']!,
                      listCopy: _listCopy(state),
                    ),
                    routes: [
                      _studioEditRoute(),
                      GoRoute(
                        path: 'media',
                        builder: (context, state) => EntityMediaGridPage(
                          entityId: state.pathParameters['id']!,
                          filterKind: EntityMediaFilterKind.studio,
                        ),
                      ),
                      GoRoute(
                        path: 'galleries',
                        builder: (context, state) => EntityGalleryGridPage(
                          entityId: state.pathParameters['id']!,
                          filterKind: EntityGalleryFilterKind.studio,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tags',
                builder: (context, state) => const TagsPage(),
                routes: [
                  GoRoute(
                    path: 'tag/:id',
                    builder: (context, state) => TagDetailsPage(
                      tagId: state.pathParameters['id']!,
                      listCopy: _listCopy(state),
                    ),
                    routes: [
                      GoRoute(
                        path: 'media',
                        builder: (context, state) => EntityMediaGridPage(
                          entityId: state.pathParameters['id']!,
                          filterKind: EntityMediaFilterKind.tag,
                        ),
                      ),
                      GoRoute(
                        path: 'galleries',
                        builder: (context, state) => EntityGalleryGridPage(
                          entityId: state.pathParameters['id']!,
                          filterKind: EntityGalleryFilterKind.tag,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/galleries',
                builder: (context, state) => const GalleriesPage(),
                routes: [
                  _galleryBrowserRoute('gallery/:id', '/galleries/gallery'),
                  // One borrowed copy per source branch; see galleryLocation.
                  for (final tab in NavigationTabType.values)
                    if (tab != NavigationTabType.galleries)
                      _galleryBrowserRoute(
                        'from/${tab.name}/:id',
                        '/galleries/from/${tab.name}',
                      ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/groups',
                builder: (context, state) => const GroupsPage(),
                routes: [
                  GoRoute(
                    path: 'group/:id',
                    builder: (context, state) => GroupDetailsPage(
                      groupId: state.pathParameters['id']!,
                      listCopy: _listCopy(state),
                    ),
                    routes: [
                      GoRoute(
                        path: 'media',
                        builder: (context, state) => EntityMediaGridPage(
                          entityId: state.pathParameters['id']!,
                          filterKind: EntityMediaFilterKind.group,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              // Keep existing image links while giving Images its own tab state.
              GoRoute(
                path: '/galleries/images',
                builder: (context, state) => Consumer(
                  builder: (context, ref, _) => ImagesPage(
                    leading:
                        ref
                            .watch(navigationTabsProvider)
                            .any(
                              (tab) =>
                                  tab.type == NavigationTabType.images &&
                                  tab.visible,
                            )
                        ? null
                        : BackButton(onPressed: () => context.go('/galleries')),
                  ),
                ),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => ImageFullscreenPage(
                      imageId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/scenes/markers',
                builder: (context, state) => Consumer(
                  builder: (context, ref, _) => SceneMarkersPage(
                    leading:
                        ref
                            .watch(navigationTabsProvider)
                            .any(
                              (tab) =>
                                  tab.type == NavigationTabType.markers &&
                                  tab.visible,
                            )
                        ? null
                        : BackButton(onPressed: () => context.go('/scenes')),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      // Details above the tab shell (see [AppRouter]) and legacy absolute paths.
      GoRoute(
        path: '/scene/:id',
        builder: (context, state) => SceneDetailsPage(
          sceneId: state.pathParameters['id']!,
          autoPlayOnMount: state.extra is bool ? state.extra as bool : false,
          startPosition: SceneNavigation.startPositionOf(state.uri),
        ),
        routes: [_sceneEditRoute()],
      ),
      _folderMediaRoute('/folder/media'),
      GoRoute(
        path: '/performer/:id',
        builder: (context, state) => PerformerDetailsPage(
          performerId: state.pathParameters['id']!,
          listCopy: _listCopy(state),
        ),
        routes: [
          _performerEditRoute(),
          GoRoute(
            path: 'media',
            builder: (context, state) => EntityMediaGridPage(
              entityId: state.pathParameters['id']!,
              filterKind: EntityMediaFilterKind.performer,
            ),
          ),
          GoRoute(
            path: 'galleries',
            builder: (context, state) => EntityGalleryGridPage(
              entityId: state.pathParameters['id']!,
              filterKind: EntityGalleryFilterKind.performer,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/studio/:id',
        builder: (context, state) => StudioDetailsPage(
          studioId: state.pathParameters['id']!,
          listCopy: _listCopy(state),
        ),
        routes: [
          _studioEditRoute(),
          GoRoute(
            path: 'media',
            builder: (context, state) => EntityMediaGridPage(
              entityId: state.pathParameters['id']!,
              filterKind: EntityMediaFilterKind.studio,
            ),
          ),
          GoRoute(
            path: 'galleries',
            builder: (context, state) => EntityGalleryGridPage(
              entityId: state.pathParameters['id']!,
              filterKind: EntityGalleryFilterKind.studio,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/tag/:id',
        builder: (context, state) => TagDetailsPage(
          tagId: state.pathParameters['id']!,
          listCopy: _listCopy(state),
        ),
        routes: [
          GoRoute(
            path: 'media',
            builder: (context, state) => EntityMediaGridPage(
              entityId: state.pathParameters['id']!,
              filterKind: EntityMediaFilterKind.tag,
            ),
          ),
          GoRoute(
            path: 'galleries',
            builder: (context, state) => EntityGalleryGridPage(
              entityId: state.pathParameters['id']!,
              filterKind: EntityGalleryFilterKind.tag,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/group/:id',
        builder: (context, state) => GroupDetailsPage(
          groupId: state.pathParameters['id']!,
          listCopy: _listCopy(state),
        ),
        routes: [
          GoRoute(
            path: 'media',
            builder: (context, state) => EntityMediaGridPage(
              entityId: state.pathParameters['id']!,
              filterKind: EntityMediaFilterKind.group,
            ),
          ),
        ],
      ),
      _galleryBrowserRoute('/gallery/:id', '/gallery'),
      for (final kind in EntityGalleryFilterKind.values)
        _scopedImageBrowserRoute(
          path: '/entity-images/${kind.name}/:id',
          browser: (state) => ImageBrowserContext.entity(
            kind,
            state.pathParameters['id']!,
            path:
                '/entity-images/${kind.name}/${Uri.encodeComponent(state.pathParameters['id']!)}',
          ),
          builder: (context, state) => const ImagesPage(),
        ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsHubPage(),
        routes: [
          GoRoute(
            path: 'server',
            builder: (context, state) => const ServerSettingsPage(),
          ),
          GoRoute(
            path: 'playback',
            builder: (context, state) => const PlaybackSettingsPage(),
            routes: [
              GoRoute(
                path: 'controls',
                builder: (context, state) =>
                    const PlayerControlsCustomizationPage(),
              ),
            ],
          ),
          GoRoute(
            path: 'appearance',
            builder: (context, state) => const AppearanceSettingsPage(),
          ),
          GoRoute(
            path: 'interface',
            builder: (context, state) => const InterfaceSettingsPage(),
            routes: [
              GoRoute(
                path: 'navigation',
                builder: (context, state) =>
                    const NavigationCustomizationPage(),
              ),
              GoRoute(
                path: 'details-pages',
                builder: (context, state) =>
                    const DetailStripsCustomizationPage(),
              ),
            ],
          ),
          GoRoute(
            path: 'support',
            builder: (context, state) => const SupportSettingsPage(),
          ),
          GoRoute(
            path: 'develop',
            builder: (context, state) => const DeveloperSettingsPage(),
          ),
          GoRoute(
            path: 'keybinds',
            builder: (context, state) => const KeybindSettingsPage(),
          ),
          GoRoute(
            path: 'storage',
            builder: (context, state) => const StorageSettingsPage(),
          ),
          GoRoute(
            path: 'security',
            builder: (context, state) => const SecuritySettingsPage(),
          ),
          GoRoute(
            path: 'logs',
            builder: (context, state) => const DebugLogViewerPage(),
            routes: [
              GoRoute(
                path: 'server-errors',
                builder: (context, state) => const ServerErrorLogsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/tools',
        builder: (context, state) => const ToolsPage(),
        routes: [
          GoRoute(
            path: 'library-scan',
            builder: (context, state) =>
                const LibraryTaskPage(task: LibraryTask.scan),
          ),
          GoRoute(
            path: 'generate-content',
            builder: (context, state) =>
                const LibraryTaskPage(task: LibraryTask.generate),
          ),
          GoRoute(
            path: 'scene-deduplication',
            builder: (context, state) => const SceneDeduplicationPage(),
          ),
          GoRoute(
            path: 'scene-tagger',
            builder: (context, state) => const SceneTaggerPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/image/:id',
        builder: (context, state) =>
            ImageFullscreenPage(imageId: state.pathParameters['id']!),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
