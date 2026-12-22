import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/section_header.dart';
import '../../../../core/presentation/widgets/section_panel.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../domain/entities/scene.dart';
import 'scene_strip.dart';

/// Details-page section previewing an entity's scenes.
class EntityScenesSection extends StatelessWidget {
  const EntityScenesSection({
    super.key,
    required this.scenes,
    required this.queueId,
    required this.location,
  });

  final AsyncValue<List<Scene>> scenes;
  final String queueId;

  /// Opened by View all.
  final String location;

  @override
  Widget build(BuildContext context) {
    return SectionPanel(
      margin: EdgeInsets.only(bottom: context.dimensions.spacingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: context.l10n.details_media,
            onViewAll: () => context.push(location),
            padding: EdgeInsets.zero,
          ),
          scenes.when(
            data: (scenes) => Padding(
              padding: EdgeInsets.only(top: context.dimensions.spacingMedium),
              child: SceneStrip(
                scenes: scenes,
                queueId: queueId,
                onTap: (scene) =>
                    context.push('/scenes/scene/${scene.id}', extra: true),
              ),
            ),
            loading: () => const SizedBox(
              height: 100,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, stack) => Text(
              context.requestErrorMessage(err),
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
