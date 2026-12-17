import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/l10n_extensions.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';

import '../../widgets/settings_page_shell.dart';
import '../../providers/update_provider.dart';
import '../../widgets/app_update_dialog.dart';
import '../../../../../core/utils/app_log_store.dart';

class SupportSettingsPage extends ConsumerStatefulWidget {
  const SupportSettingsPage({super.key});

  @override
  ConsumerState<SupportSettingsPage> createState() =>
      _SupportSettingsPageState();
}

class _SupportSettingsPageState extends ConsumerState<SupportSettingsPage> {
  @override
  void initState() {
    super.initState();
    // Reuse an in-flight check, but never a previous visit's result.
    if (!ref.read(appUpdateProvider).isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.invalidate(appUpdateProvider);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsPageShell(
      title: l10n.settings_support_title,
      child: SettingsPageBody(
        padding: EdgeInsets.all(context.dimensions.spacingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Update check section
            ref
                .watch(appUpdateProvider)
                .when(
                  skipLoadingOnRefresh: false,
                  data: (updateInfo) {
                    if (updateInfo != null && updateInfo.isUpdateAvailable) {
                      final inApp = canInstallUpdateInApp(updateInfo);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SettingsSectionCard(
                            title: l10n.settings_support_update_available,
                            subtitle:
                                l10n.settings_support_update_available_subtitle,
                            child: SettingsActionCard(
                              icon: Icons.system_update_rounded,
                              title: l10n.settings_support_update_to(
                                updateInfo.latestVersion,
                              ),
                              subtitle:
                                  l10n.settings_support_update_to_subtitle,
                              trailing: Icon(
                                inApp
                                    ? Icons.download_rounded
                                    : Icons.open_in_new_rounded,
                                size: 18 * context.dimensions.fontSizeFactor,
                              ),
                              onTap: () async {
                                if (inApp) {
                                  await showDialog<void>(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (_) =>
                                        AppUpdateDialog(updateInfo: updateInfo),
                                  );
                                  return;
                                }
                                final url = Uri.parse(updateInfo.releaseUrl);
                                try {
                                  if (await canLaunchUrl(url)) {
                                    await launchUrl(
                                      url,
                                      mode: LaunchMode.externalApplication,
                                    );
                                  }
                                } on Exception catch (error, stackTrace) {
                                  AppLogStore.instance.addError(
                                    'build',
                                    error,
                                    stackTrace,
                                    source: 'support_settings_page',
                                  );
                                }
                              },
                            ),
                          ),
                          SizedBox(height: context.dimensions.spacingLarge),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),

            SettingsSectionCard(
              title: l10n.settings_support_update_channel,
              subtitle: l10n.settings_support_update_channel_subtitle,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(l10n.settings_support_update_channel_stable),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(l10n.settings_support_update_channel_nightly),
                  ),
                ],
                selected: {ref.watch(nightlyUpdateChannelProvider)},
                onSelectionChanged: (selection) => ref
                    .read(nightlyUpdateChannelProvider.notifier)
                    .set(selection.single),
              ),
            ),
            SizedBox(height: context.dimensions.spacingLarge),

            SettingsSectionCard(
              title: l10n.settings_support_about,
              subtitle: l10n.settings_support_about_subtitle,
              child: Column(
                children: [
                  ref
                      .watch(appVersionProvider)
                      .when(
                        data: (version) => SettingsActionCard(
                          icon: Icons.info_outline_rounded,
                          title: l10n.settings_support_version,
                          subtitle: '${l10n.appTitle} $version',
                          onTap: () async {
                            final url = Uri.parse(
                              'https://github.com/Alchemist-Aloha/StashFlow/releases',
                            );
                            try {
                              if (await canLaunchUrl(url)) {
                                await launchUrl(
                                  url,
                                  mode: LaunchMode.externalApplication,
                                );
                              }
                            } on Exception catch (error, stackTrace) {
                              AppLogStore.instance.addError(
                                'build',
                                error,
                                stackTrace,
                                source: 'support_settings_page',
                              );
                            }
                          },
                        ),
                        loading: () => SettingsActionCard(
                          icon: Icons.info_outline_rounded,
                          title: l10n.settings_support_version,
                          subtitle: l10n.settings_support_version_loading,
                          onTap: () {},
                        ),
                        error: (err, stack) => SettingsActionCard(
                          icon: Icons.info_outline_rounded,
                          title: l10n.settings_support_version,
                          subtitle: l10n.settings_support_version_unavailable,
                          onTap: () {},
                        ),
                      ),
                  SizedBox(height: context.dimensions.spacingSmall),
                  SettingsActionCard(
                    icon: Icons.code_rounded,
                    title: l10n.settings_support_github,
                    subtitle: l10n.settings_support_github_subtitle,
                    trailing: Icon(
                      Icons.open_in_new_rounded,
                      size: 18 * context.dimensions.fontSizeFactor,
                    ),
                    onTap: () async {
                      final url = Uri.parse(
                        'https://github.com/Alchemist-Aloha/StashFlow',
                      );
                      try {
                        if (await canLaunchUrl(url)) {
                          await launchUrl(
                            url,
                            mode: LaunchMode.externalApplication,
                          );
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  l10n.settings_support_github_error,
                                ),
                              ),
                            );
                          }
                        }
                      } on Exception catch (e, stackTrace) {
                        AppLogStore.instance.addError(
                          'build',
                          e,
                          stackTrace,
                          source: 'support_settings_page',
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.l10n.common_error(e.toString()),
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                  SizedBox(height: context.dimensions.spacingSmall),
                  SettingsActionCard(
                    icon: Icons.bug_report_rounded,
                    title: l10n.settings_support_issues,
                    subtitle: l10n.settings_support_issues_subtitle,
                    trailing: Icon(
                      Icons.open_in_new_rounded,
                      size: 18 * context.dimensions.fontSizeFactor,
                    ),
                    onTap: () async {
                      final url = Uri.parse(
                        'https://github.com/Alchemist-Aloha/StashFlow/issues',
                      );
                      try {
                        if (await canLaunchUrl(url)) {
                          await launchUrl(
                            url,
                            mode: LaunchMode.externalApplication,
                          );
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  l10n.settings_support_github_error,
                                ),
                              ),
                            );
                          }
                        }
                      } on Exception catch (e, stackTrace) {
                        AppLogStore.instance.addError(
                          'build',
                          e,
                          stackTrace,
                          source: 'support_settings_page',
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.l10n.common_error(e.toString()),
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
