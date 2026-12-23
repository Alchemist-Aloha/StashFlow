import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stash_app_flutter/core/data/auth/biometric_auth_service.dart';
import 'package:stash_app_flutter/core/presentation/theme/app_theme.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/app_lock_settings_provider.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/recents_preview_provider.dart';

import '../../widgets/settings_page_shell.dart';

class SecuritySettingsPage extends ConsumerWidget {
  const SecuritySettingsPage({super.key});

  static const _backgroundTimeoutOptions = <int>[0, 5, 10, 30, 60, 120, 300];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appLockSettingsProvider);
    final notifier = ref.read(appLockSettingsProvider.notifier);
    final biometricAvailable =
        ref.watch(biometricAvailableProvider).value ?? false;

    return SettingsPageShell(
      title: context.l10n.settings_security_title,
      child: SettingsPageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsSectionCard(
              title: context.l10n.settings_security_app_lock,
              subtitle: context.l10n.settings_security_app_lock_subtitle,
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.settings_security_passcode),
                    subtitle: Text(
                      settings.hasPasscode
                          ? context.l10n.settings_security_passcode_configured
                          : context
                                .l10n
                                .settings_security_passcode_not_configured,
                    ),
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () async {
                            final passcode = await _showPasscodeDialog(context);
                            if (passcode == null) return;
                            await notifier.setPasscode(passcode);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    context
                                        .l10n
                                        .settings_security_passcode_saved,
                                  ),
                                ),
                              );
                            }
                          },
                          child: Text(
                            settings.hasPasscode
                                ? context.l10n.common_change
                                : context.l10n.common_set,
                          ),
                        ),
                        if (settings.hasPasscode)
                          TextButton(
                            onPressed: () async {
                              await notifier.clearPasscode();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      context
                                          .l10n
                                          .settings_security_passcode_removed,
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Text(context.l10n.common_remove),
                          ),
                      ],
                    ),
                  ),
                  Divider(height: context.dimensions.spacingLarge),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.settings_security_enable_app_lock),
                    subtitle: Text(
                      context.l10n.settings_security_enable_app_lock_subtitle,
                    ),
                    value: settings.enabled && settings.hasPasscode,
                    onChanged: (value) async {
                      if (value && !settings.hasPasscode) {
                        final passcode = await _showPasscodeDialog(context);
                        if (passcode == null) return;
                        await notifier.setPasscode(passcode);
                      }
                      await notifier.setEnabled(value);
                    },
                  ),
                  if (biometricAvailable) ...[
                    Divider(height: context.dimensions.spacingLarge),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.fingerprint_rounded),
                      title: Text(
                        context.l10n.settings_security_biometric_unlock,
                      ),
                      subtitle: Text(
                        context
                            .l10n
                            .settings_security_biometric_unlock_subtitle,
                      ),
                      value: settings.biometricEnabled,
                      onChanged: settings.enabled && settings.hasPasscode
                          ? (value) async {
                              // Confirm the user can pass the prompt before
                              // relying on it at the lock screen.
                              if (value) {
                                final ok = await ref
                                    .read(biometricAuthServiceProvider)
                                    .authenticate(
                                      context.l10n.auth_biometric_reason,
                                    );
                                if (!ok) return;
                              }
                              await notifier.setBiometricEnabled(value);
                            }
                          : null,
                    ),
                  ],
                  Divider(height: context.dimensions.spacingLarge),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.settings_security_lock_on_launch),
                    subtitle: Text(
                      context.l10n.settings_security_lock_on_launch_subtitle,
                    ),
                    value: settings.lockOnLaunch,
                    onChanged: settings.enabled && settings.hasPasscode
                        ? notifier.setLockOnLaunch
                        : null,
                  ),
                  Divider(height: context.dimensions.spacingLarge),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      context.l10n.settings_security_background_lock_timer,
                    ),
                    subtitle: Text(
                      context
                          .l10n
                          .settings_security_background_lock_timer_subtitle,
                    ),
                    trailing: DropdownButton<int>(
                      value: settings.backgroundLockSeconds,
                      onChanged: settings.enabled && settings.hasPasscode
                          ? (value) {
                              if (value != null) {
                                unawaited(
                                  notifier.setBackgroundLockSeconds(value),
                                );
                              }
                            }
                          : null,
                      items: _backgroundTimeoutOptions
                          .map(
                            (seconds) => DropdownMenuItem<int>(
                              value: seconds,
                              child: Text(_formatTimeout(context, seconds)),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
            if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
              SizedBox(height: context.dimensions.spacingMedium),
              SettingsSectionCard(
                title: context.l10n.settings_security_recents_preview,
                subtitle:
                    context.l10n.settings_security_recents_preview_subtitle,
                child: SegmentedButton<RecentsPreviewMode>(
                  segments: [
                    for (final mode in RecentsPreviewMode.values)
                      ButtonSegment(
                        value: mode,
                        label: Text(switch (mode) {
                          RecentsPreviewMode.hidden =>
                            context.l10n.settings_security_recents_hidden,
                          RecentsPreviewMode.blurred =>
                            context.l10n.settings_security_recents_blurred,
                          RecentsPreviewMode.normal =>
                            context.l10n.settings_security_recents_normal,
                        }),
                      ),
                  ],
                  selected: {ref.watch(recentsPreviewModeProvider)},
                  onSelectionChanged: (selection) => unawaited(
                    ref
                        .read(recentsPreviewModeProvider.notifier)
                        .set(selection.single),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _formatTimeout(BuildContext context, int seconds) {
    if (seconds == 0) return context.l10n.common_immediately;
    if (seconds < 60) return context.l10n.common_sec(seconds);
    if (seconds % 60 == 0) return context.l10n.common_min(seconds ~/ 60);
    return context.l10n.common_s(seconds);
  }

  static Future<String?> _showPasscodeDialog(BuildContext context) async {
    final controller = TextEditingController();
    final confirmController = TextEditingController();
    String? error;

    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: Text(context.l10n.settings_security_set_passcode),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 8,
                      decoration: InputDecoration(
                        labelText:
                            context.l10n.settings_security_passcode_prompt,
                      ),
                    ),
                    TextField(
                      controller: confirmController,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 8,
                      decoration: InputDecoration(
                        labelText:
                            context.l10n.settings_security_confirm_passcode,
                      ),
                    ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(context.l10n.common_cancel),
                  ),
                  FilledButton(
                    onPressed: () {
                      final passcode = controller.text.trim();
                      final confirm = confirmController.text.trim();
                      final numeric = RegExp(r'^\d{4,8}$');
                      if (!numeric.hasMatch(passcode)) {
                        setState(
                          () => error =
                              context.l10n.settings_security_error_numeric,
                        );
                        return;
                      }
                      if (passcode != confirm) {
                        setState(
                          () => error =
                              context.l10n.settings_security_error_mismatch,
                        );
                        return;
                      }
                      Navigator.of(dialogContext).pop(passcode);
                    },
                    child: Text(context.l10n.common_save),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      controller.dispose();
      confirmController.dispose();
    }
  }
}
