import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stash_app_flutter/core/data/preferences/one_time_tips.dart';
import 'package:stash_app_flutter/core/data/preferences/shared_preferences_provider.dart';
import 'package:stash_app_flutter/core/data/services/server_error_logs.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/features/playback/presentation/providers/video_player_provider.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';
import 'package:stash_app_flutter/core/utils/app_log_store.dart';

import '../../providers/update_provider.dart';
import '../../widgets/settings_page_shell.dart';

class DeveloperSettingsPage extends ConsumerStatefulWidget {
  const DeveloperSettingsPage({super.key});

  @override
  ConsumerState<DeveloperSettingsPage> createState() =>
      _DeveloperSettingsPageState();
}

class _DeveloperSettingsPageState extends ConsumerState<DeveloperSettingsPage> {
  static const _showVideoDebugInfoKey = 'show_video_debug_info';
  static const _enableDebugLoggingKey = 'enable_debug_logging';

  bool _showVideoDebugInfo = false;
  bool _enableDebugLogging = false;
  bool _saveServerErrorLogs = false;
  int _serverErrorLogLines = ServerErrorLogs.defaultLines;
  bool _forceUpdateDialog = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    final prefs = ref.read(sharedPreferencesProvider);
    setState(() {
      _showVideoDebugInfo = prefs.getBool(_showVideoDebugInfoKey) ?? false;
      _enableDebugLogging = prefs.getBool(_enableDebugLoggingKey) ?? false;
      _saveServerErrorLogs = prefs.getBool(ServerErrorLogs.enabledKey) ?? false;
      _serverErrorLogLines =
          prefs.getInt(ServerErrorLogs.linesKey) ??
          ServerErrorLogs.defaultLines;
      _forceUpdateDialog = prefs.getBool(StartupUpdateCheck.forceKey) ?? false;
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(key, value);
  }

  Future<void> _applyServerErrorLogSettings() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(ServerErrorLogs.enabledKey, _saveServerErrorLogs);
    await prefs.setInt(ServerErrorLogs.linesKey, _serverErrorLogLines);
    ServerErrorLogs.instance?.configure(prefs);
  }

  Future<void> _clearServerErrorLogs() async {
    final l10n = AppLocalizations.of(context)!;
    var message = l10n.settings_develop_clear_error_logs_done;
    try {
      await ServerErrorLogs.instance?.clear();
    } on Object catch (error, stackTrace) {
      // Storage plugins can also throw binding errors.
      AppLogStore.instance.addError(
        'Clear server error logs',
        error,
        stackTrace,
        source: 'developer_settings_page',
      );
      message = l10n.settings_develop_clear_error_logs_failed;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsPageShell(
      title: l10n.settings_develop_title,
      child: SettingsPageBody(
        padding: EdgeInsets.all(context.dimensions.spacingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsSectionCard(
              title: l10n.settings_develop_diagnostics,
              subtitle: l10n.settings_develop_diagnostics_subtitle,
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(l10n.settings_develop_video_debug),
                    subtitle: Text(l10n.settings_develop_video_debug_subtitle),
                    value: _showVideoDebugInfo,
                    onChanged: (value) {
                      setState(() => _showVideoDebugInfo = value);
                      unawaited(_saveSetting(_showVideoDebugInfoKey, value));
                      ref
                          .read(playerStateProvider.notifier)
                          .setShowVideoDebugInfo(value);
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: Text(l10n.settings_develop_enable_logging),
                    subtitle: Text(
                      l10n.settings_develop_enable_logging_subtitle,
                    ),
                    value: _enableDebugLogging,
                    onChanged: (value) {
                      setState(() => _enableDebugLogging = value);
                      unawaited(_saveSetting(_enableDebugLoggingKey, value));
                      AppLogStore.instance.isEnabled = value;
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: Text(l10n.settings_develop_save_error_logs),
                    subtitle: Text(
                      l10n.settings_develop_save_error_logs_subtitle,
                    ),
                    value: _saveServerErrorLogs,
                    onChanged: _enableDebugLogging
                        ? (value) {
                            setState(() => _saveServerErrorLogs = value);
                            unawaited(_applyServerErrorLogSettings());
                          }
                        : null,
                  ),
                  if (_enableDebugLogging && _saveServerErrorLogs)
                    Padding(
                      padding: EdgeInsets.all(context.dimensions.spacingMedium),
                      child: DropdownButtonFormField<int>(
                        initialValue: _serverErrorLogLines,
                        decoration: InputDecoration(
                          labelText: l10n.settings_develop_error_log_lines,
                        ),
                        items: [
                          for (final lines in ServerErrorLogs.lineOptions)
                            DropdownMenuItem(
                              value: lines,
                              child: Text('$lines'),
                            ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _serverErrorLogLines = value);
                          unawaited(_applyServerErrorLogSettings());
                        },
                      ),
                    ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: Text(l10n.settings_develop_force_update_dialog),
                    subtitle: Text(
                      l10n.settings_develop_force_update_dialog_subtitle,
                    ),
                    value: _forceUpdateDialog,
                    onChanged: (value) {
                      setState(() => _forceUpdateDialog = value);
                      unawaited(
                        _saveSetting(StartupUpdateCheck.forceKey, value),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SettingsActionCard(
                    icon: Icons.bug_report_outlined,
                    title: l10n.settings_develop_log_viewer,
                    subtitle: l10n.settings_develop_log_viewer_subtitle,
                    onTap: () => context.push('/settings/logs'),
                  ),
                  const Divider(height: 1),
                  SettingsActionCard(
                    icon: Icons.delete_outline,
                    title: l10n.settings_develop_clear_error_logs,
                    subtitle: l10n.settings_develop_clear_error_logs_subtitle,
                    onTap: _clearServerErrorLogs,
                  ),
                  const Divider(height: 1),
                  SettingsActionCard(
                    key: const Key('reset-one-time-tips'),
                    icon: Icons.restart_alt_rounded,
                    title: l10n.settings_develop_reset_onboarding,
                    subtitle: l10n.settings_develop_reset_onboarding_subtitle,
                    onTap: () async {
                      await OneTimeTip.armAll(
                        ref.read(sharedPreferencesProvider),
                        force: true,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.settings_develop_reset_onboarding_done,
                          ),
                        ),
                      );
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
