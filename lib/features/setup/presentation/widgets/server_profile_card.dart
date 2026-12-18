import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stash_app_flutter/core/tv/android_tv_provider.dart';
import 'package:stash_app_flutter/core/tv/tv_focus_widgets.dart';

import '../../../../core/utils/l10n_extensions.dart';

import 'package:stash_app_flutter/l10n/app_localizations.dart';

import '../../../../core/domain/entities/server_profile.dart';
import '../providers/connection_provider.dart';
import '../../../../core/data/server_profiles/server_profiles_provider.dart';

class ServerProfileCard extends ConsumerWidget {
  final ServerProfile profile;
  final VoidCallback onEdit;
  final bool autofocus;

  const ServerProfileCard({
    super.key,
    required this.profile,
    required this.onEdit,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final activeProfile = ref.watch(activeProfileProvider);
    final isActive = activeProfile?.id == profile.id;

    // Only watch connection status for the active profile.
    // This makes the connection check more robust by focusing on the selected server
    // and ensuring a fresh check happens when a profile becomes active.
    final connectionStatus = isActive
        ? ref.watch(connectionStatusProvider(profile))
        : null;

    void activateProfile() {
      unawaited(
        ref.read(activeServerProfileIdProvider.notifier).set(profile.id),
      );
    }

    final profileSummary = Row(
      children: [
        _buildActiveIndicator(context, isActive),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name ?? profile.baseUrl,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                profile.baseUrl,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (isActive) ...[
                const SizedBox(height: 8),
                _buildStatusRow(context, connectionStatus!, l10n),
              ],
            ],
          ),
        ),
      ],
    );

    final editButton = IconButton(
      icon: const Icon(Icons.edit_outlined),
      onPressed: onEdit,
      tooltip: l10n.common_edit,
    );

    if (AndroidTvScope.of(context)) {
      return Card(
        elevation: isActive ? 4 : 1,
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isActive
              ? BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                )
              : BorderSide.none,
        ),
        child: Row(
          children: [
            Expanded(
              child: TvFocusHighlight(
                autofocus: autofocus,
                scaleOnFocus: 1.01,
                borderRadius: BorderRadius.circular(12),
                onTap: activateProfile,
                onLongPress: onEdit,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: profileSummary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: editButton,
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: isActive ? 4 : 1,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isActive
            ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: activateProfile,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(child: profileSummary),
              editButton,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveIndicator(BuildContext context, bool isActive) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isActive
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outline,
          width: 2,
        ),
        color: isActive ? Theme.of(context).colorScheme.primary : null,
      ),
      child: isActive
          ? Icon(
              Icons.check,
              size: 16,
              color: Theme.of(context).colorScheme.onPrimary,
            )
          : null,
    );
  }

  Widget _buildStatusRow(
    BuildContext context,
    AsyncValue<String> status,
    AppLocalizations l10n,
  ) {
    return Row(
      children: [
        status.when(
          data: (version) => Icon(
            Icons.check_circle_outline,
            size: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
          loading: () => const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          error: (_, _) => Icon(
            Icons.error_outline,
            size: 16,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            status.when(
              data: (version) => version,
              loading: () => l10n.settings_server_checking,
              error: (e, _) => context.requestErrorMessage(e),
            ),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: status.when(
                data: (_) => Theme.of(context).colorScheme.primary,
                loading: () => null,
                error: (_, _) => Theme.of(context).colorScheme.error,
              ),
            ),
            maxLines: status.hasError ? null : 1,
          ),
        ),
      ],
    );
  }
}
