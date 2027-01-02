import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_client.dart';
import 'package:stash_app_flutter/core/data/graphql/media_headers_provider.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/tv/android_tv_provider.dart';
import 'package:stash_app_flutter/core/tv/tv_focus_widgets.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/gallery_details_provider.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/gallery_list_provider.dart';
import 'package:stash_app_flutter/features/groups/presentation/providers/group_details_provider.dart';
import 'package:stash_app_flutter/features/groups/presentation/providers/group_list_provider.dart';
import 'package:stash_app_flutter/features/performers/presentation/providers/performer_details_provider.dart';
import 'package:stash_app_flutter/features/performers/presentation/providers/performer_list_provider.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/entity_gallery_filter_scope.dart';
import 'package:stash_app_flutter/features/scenes/data/repositories/stream_resolver.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/entity_media_filter_scope.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_details_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_list_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/playback_queue_provider.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';
import 'package:stash_app_flutter/features/scenes/presentation/scene_navigation.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/connection_provider.dart';
import 'package:stash_app_flutter/core/data/server_profiles/server_profiles_provider.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/server_profile_card.dart';
import 'package:stash_app_flutter/features/setup/presentation/widgets/server_profile_drawer.dart';
import 'package:stash_app_flutter/features/studios/presentation/providers/studio_details_provider.dart';
import 'package:stash_app_flutter/features/studios/presentation/providers/studio_list_provider.dart';
import 'package:stash_app_flutter/features/tags/presentation/providers/tag_details_provider.dart';
import 'package:stash_app_flutter/features/tags/presentation/providers/tag_list_provider.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../widgets/settings_page_shell.dart';
import '../../widgets/timeout_slider.dart';
import '../../../../../core/domain/entities/server_profile.dart';

class ServerSettingsPage extends ConsumerStatefulWidget {
  const ServerSettingsPage({super.key});

  @override
  ConsumerState<ServerSettingsPage> createState() => _ServerSettingsPageState();
}

class _ServerSettingsPageState extends ConsumerState<ServerSettingsPage> {
  late bool _checkRedirects = mediaRedirectCheckEnabled(
    ref.read(sharedPreferencesProvider),
  );

  Future<void> _flushRuntimeCachesAfterServerChange() async {
    final currentClient = ref.read(graphqlClientProvider);
    currentClient.cache.store.reset();

    ref.read(playerStateProvider.notifier).stop();

    ref.invalidate(serverUrlProvider);
    ref.invalidate(serverApiKeyProvider);
    ref.invalidate(graphqlClientProvider);
    ref.invalidate(connectionStatusProvider);
    ref.invalidate(mediaHeadersProvider);

    ref.invalidate(sceneListProvider);
    ref.invalidate(sceneDetailsProvider);
    ref.invalidate(streamResolverProvider);
    // IDs repeat across servers, so no scene of the old one may be reused.
    ref.invalidate(playbackQueueProvider);
    ref.invalidate(sceneRandomNavigationProvider);

    ref.invalidate(performerListProvider);
    ref.invalidate(performerDetailsProvider);

    ref.invalidate(studioListProvider);
    ref.invalidate(studioDetailsProvider);

    ref.invalidate(tagListProvider);
    ref.invalidate(tagDetailsProvider);

    ref.invalidate(entityMediaPreviewProvider);
    ref.invalidate(entityMediaGridProvider);
    ref.invalidate(entityGalleryPreviewProvider);
    ref.invalidate(entityGalleryGridProvider);

    ref.invalidate(galleryListProvider);
    ref.invalidate(galleryDetailsProvider);
    ref.invalidate(groupListProvider);
    ref.invalidate(groupDetailsProvider);
  }

  void _showProfileDrawer([ServerProfile? profile]) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (context) => ServerProfileDrawer(profile: profile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profiles = ref.watch(serverProfilesProvider);

    ref.listen(activeServerProfileIdProvider, (previous, next) async {
      if (previous != next && next != null) {
        await _flushRuntimeCachesAfterServerChange();
      }
    });

    final isAndroidTv = AndroidTvScope.of(context);

    return SettingsPageShell(
      title: '${l10n.settings_server} ${l10n.settings_title}',
      floatingActionButton: TvFocusOutline(
        borderRadius: BorderRadius.circular(16),
        ensureVisible: false,
        child: FloatingActionButton(
          tooltip: l10n.settings_server_profile_add,
          onPressed: _showProfileDrawer,
          child: const Icon(Icons.add),
        ),
      ),
      child: profiles.isEmpty
          ? SettingsPageBody(
              child: SettingsEmptyState(
                icon: Icons.dns_rounded,
                title: l10n.settings_server_profile_empty,
                action: ElevatedButton.icon(
                  autofocus: isAndroidTv,
                  onPressed: _showProfileDrawer,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.settings_server_profile_add),
                ),
              ),
            )
          : SettingsPageBody(
              scrollable: false,
              padding: EdgeInsets.all(context.dimensions.spacingMedium),
              child: ListView.builder(
                // Keeps the settings clear of the floating button.
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: profiles.length + 1,
                itemBuilder: (context, index) {
                  if (index == profiles.length) {
                    return SettingsPanelCard(
                      child: Column(
                        children: [
                          TimeoutSlider(
                            key: const Key('graphql-timeout-slider'),
                            setting: graphqlTimeoutSetting,
                            title: l10n.settings_server_timeout,
                            subtitle: l10n.settings_server_timeout_subtitle,
                          ),
                          // Browsers play without headers, so nothing can leak.
                          if (!kIsWeb)
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.settings_server_redirect_check),
                              subtitle: Text(
                                l10n.settings_server_redirect_check_subtitle,
                              ),
                              value: _checkRedirects,
                              onChanged: (value) {
                                setState(() => _checkRedirects = value);
                                unawaited(
                                  ref
                                      .read(sharedPreferencesProvider)
                                      .setBool(mediaRedirectCheckKey, value),
                                );
                              },
                            ),
                        ],
                      ),
                    );
                  }
                  final profile = profiles[index];
                  return ServerProfileCard(
                    profile: profile,
                    autofocus: isAndroidTv && index == 0,
                    onEdit: () => _showProfileDrawer(profile),
                  );
                },
              ),
            ),
    );
  }
}
