import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/l10n_extensions.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/scene_filter.dart';
import '../../../../core/domain/entities/criterion.dart';
import '../providers/scene_list_provider.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/filter_bottom_sheet_scaffold.dart';
import '../../../../core/presentation/widgets/filter_widgets.dart';

import 'package:stash_app_flutter/features/related_entities/presentation/widgets/entity_filter_inputs.dart';

import '../../../studios/domain/entities/studio.dart';
import '../../../performers/domain/entities/performer.dart';
import '../../../tags/domain/entities/tag.dart';
import '../../../groups/domain/entities/group.dart';
import '../../../galleries/domain/entities/gallery.dart';
import '../../../../core/domain/entities/filter_options.dart';

class SceneFilterPanel extends ConsumerStatefulWidget {
  const SceneFilterPanel({
    super.key,
    this.initialFilter,
    this.initialOrganized,
    this.onApply,
    this.onSaveDefault,
    this.saveSuccessMessage,
  });

  final SceneFilter? initialFilter;
  final OrganizedFilter? initialOrganized;
  final void Function(SceneFilter filter, OrganizedFilter organized)? onApply;
  final Future<void> Function(SceneFilter filter, OrganizedFilter organized)?
  onSaveDefault;
  final String? saveSuccessMessage;

  @override
  ConsumerState<SceneFilterPanel> createState() => _SceneFilterPanelState();
}

class _SceneFilterPanelState extends ConsumerState<SceneFilterPanel> {
  late SceneFilter _tempFilter;
  late OrganizedFilter _tempOrganized;

  @override
  void initState() {
    super.initState();
    _tempFilter = widget.initialFilter ?? ref.read(sceneFilterStateProvider);
    _tempOrganized =
        widget.initialOrganized ?? ref.read(sceneOrganizedOnlyProvider);
  }

  void _applyFilter() {
    final onApply = widget.onApply;
    if (onApply != null) {
      onApply(_tempFilter, _tempOrganized);
      return;
    }

    ref.read(sceneFilterStateProvider.notifier).update(_tempFilter);
    ref.read(sceneOrganizedOnlyProvider.notifier).set(_tempOrganized);
  }

  Future<void> _saveDefaultFilter() async {
    final onSaveDefault = widget.onSaveDefault;
    if (onSaveDefault != null) {
      await onSaveDefault(_tempFilter, _tempOrganized);
      return;
    }

    _applyFilter();
    await Future.wait([
      ref.read(sceneFilterStateProvider.notifier).saveAsDefault(),
      ref.read(sceneOrganizedOnlyProvider.notifier).saveAsDefault(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return FilterBottomSheetScaffold(
      title: context.l10n.scenes_filter_title,
      onReset: () {
        setState(() {
          _tempFilter = SceneFilter.empty();
          _tempOrganized = OrganizedFilter.all;
        });
      },
      body: Column(
        children: [
          _buildGeneralSection(),
          _buildPerformerSection(),
          _buildLibrarySection(),
          _buildMetadataSection(),
          _buildMediaInfoSection(),
          _buildUsageSection(),
          _buildSystemSection(),
        ],
      ),
      onApply: _applyFilter,
      onSaveDefault: _saveDefaultFilter,
      saveDefaultSuccessMessage:
          widget.saveSuccessMessage ?? context.l10n.scenes_filter_saved,
    );
  }

  Widget _buildGeneralSection() {
    return FilterSection(
      title: context.l10n.filter_group_general,
      initiallyExpanded: true,
      children: [
        StringCriterionInput(
          label: context.l10n.common_title,
          value: _tempFilter.title,
          onChanged: (value) =>
              setState(() => _tempFilter = _tempFilter.copyWith(title: value)),
        ),
        RatingCriterionInput(
          criterion: _tempFilter.rating100,
          onChanged: (value) => setState(
            () => _tempFilter = _tempFilter.copyWith(rating100: value),
          ),
        ),
        BooleanCriterionInput(
          label: context.l10n.common_organized,
          value: _tempOrganized.toBool(),
          onChanged: (value) =>
              setState(() => _tempOrganized = OrganizedFilter.fromBool(value)),
        ),
      ],
    );
  }

  Widget _buildPerformerSection() {
    return FilterSection(
      title: context.l10n.filter_group_performer,
      children: [
        EntityCriterionInput<Performer>(
          label: 'Performers',
          providerType: 'performer',
          criterion: _tempFilter.performers,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(
              performers: val as MultiCriterion?,
            ),
          ),
        ),
        EntityCriterionInput<Tag>(
          label: 'Performer Tags',
          providerType: 'tag',
          criterion: _tempFilter.performerTags,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(
              performerTags: val as HierarchicalMultiCriterion?,
            ),
          ),
          isHierarchical: true,
        ),
        IntCriterionInput(
          label: context.l10n.scenes_field_performer_age,
          value: _tempFilter.performerAge,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(performerAge: val),
          ),
        ),
        BooleanCriterionInput(
          label: context.l10n.common_favorite,
          value: _tempFilter.performerFavorite,
          onChanged: (value) => setState(
            () => _tempFilter = _tempFilter.copyWith(performerFavorite: value),
          ),
        ),
        IntCriterionInput(
          label: context.l10n.scenes_field_performer_count,
          value: _tempFilter.performerCount,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(performerCount: val),
          ),
        ),
      ],
    );
  }

  Widget _buildLibrarySection() {
    return FilterSection(
      title: context.l10n.filter_group_library,
      children: [
        EntityCriterionInput<Studio>(
          label: 'Studios',
          providerType: 'studio',
          criterion: _tempFilter.studios,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(
              studios: val as HierarchicalMultiCriterion?,
            ),
          ),
          isHierarchical: true,
        ),
        EntityCriterionInput<Group>(
          label: 'Groups',
          providerType: 'group',
          criterion: _tempFilter.groups,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(
              groups: val as HierarchicalMultiCriterion?,
            ),
          ),
          isHierarchical: true,
        ),
        EntityCriterionInput<Gallery>(
          label: 'Galleries',
          providerType: 'gallery',
          criterion: _tempFilter.galleries,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(
              galleries: val as MultiCriterion?,
            ),
          ),
        ),
        EntityCriterionInput<Tag>(
          label: 'Tags',
          providerType: 'tag',
          criterion: _tempFilter.tags,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(
              tags: val as HierarchicalMultiCriterion?,
            ),
          ),
          isHierarchical: true,
        ),
        IntCriterionInput(
          label: context.l10n.scenes_field_tag_count,
          value: _tempFilter.tagCount,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(tagCount: val)),
        ),
        HierarchicalIdCriterionInput(
          label: context.l10n.filter_folder,
          value: _tempFilter.folder,
          onChanged: (value) =>
              setState(() => _tempFilter = _tempFilter.copyWith(folder: value)),
        ),
      ],
    );
  }

  Widget _buildMetadataSection() {
    return FilterSection(
      title: context.l10n.filter_group_metadata,
      children: [
        StringCriterionInput(
          label: context.l10n.scenes_field_code,
          value: _tempFilter.code,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(code: val)),
        ),
        StringCriterionInput(
          label: context.l10n.scenes_field_details,
          value: _tempFilter.details,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(details: val)),
        ),
        StringCriterionInput(
          label: context.l10n.scenes_field_director,
          value: _tempFilter.director,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(director: val)),
        ),
        StringCriterionInput(
          label: context.l10n.scenes_field_url,
          value: _tempFilter.url,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(url: val)),
        ),
        DateCriterionInput(
          label: context.l10n.scenes_field_date,
          value: _tempFilter.date,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(date: val)),
        ),
        DateCriterionInput(
          label: context.l10n.scenes_field_production_date,
          value: _tempFilter.productionDate,
          onChanged: (value) => setState(
            () => _tempFilter = _tempFilter.copyWith(productionDate: value),
          ),
        ),
        StringCriterionInput(
          label: context.l10n.scenes_field_path,
          value: _tempFilter.path,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(path: val)),
        ),
        StringCriterionInput(
          label: context.l10n.scenes_field_captions,
          value: _tempFilter.captions,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(captions: val)),
        ),
      ],
    );
  }

  Widget _buildMediaInfoSection() {
    return FilterSection(
      title: context.l10n.filter_group_media_info,
      children: [
        _buildResolutionFilter(),
        _buildOrientationFilter(),
        IntCriterionInput(
          label: context.l10n.scenes_field_duration,
          value: _tempFilter.duration,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(duration: val)),
        ),
        IntCriterionInput(
          label: context.l10n.scenes_field_bitrate,
          value: _tempFilter.bitrate,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(bitrate: val)),
        ),
        StringCriterionInput(
          label: context.l10n.scenes_field_video_codec,
          value: _tempFilter.videoCodec,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(videoCodec: val),
          ),
        ),
        PhashCriterionInput(
          label: context.l10n.scenes_field_phash,
          value: _tempFilter.phashDistance,
          onChanged: (value) => setState(
            () => _tempFilter = _tempFilter.copyWith(phashDistance: value),
          ),
        ),
        StringCriterionInput(
          label: context.l10n.scenes_field_audio_codec,
          value: _tempFilter.audioCodec,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(audioCodec: val),
          ),
        ),
        IntCriterionInput(
          label: context.l10n.scenes_field_framerate,
          value: _tempFilter.framerate,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(framerate: val),
          ),
        ),
        IntCriterionInput(
          label: context.l10n.scenes_field_file_count,
          value: _tempFilter.fileCount,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(fileCount: val),
          ),
        ),
      ],
    );
  }

  Widget _buildUsageSection() {
    return FilterSection(
      title: context.l10n.filter_group_usage,
      children: [
        IntCriterionInput(
          label: context.l10n.scenes_field_play_count,
          value: _tempFilter.playCount,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(playCount: val),
          ),
        ),
        IntCriterionInput(
          label: context.l10n.scenes_field_play_duration,
          value: _tempFilter.playDuration,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(playDuration: val),
          ),
        ),
        IntCriterionInput(
          label: context.l10n.scenes_field_o_counter,
          value: _tempFilter.oCounter,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(oCounter: val)),
        ),
        DateCriterionInput(
          label: context.l10n.scenes_field_last_played_at,
          value: _tempFilter.lastPlayedAt,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(lastPlayedAt: val),
          ),
        ),
        IntCriterionInput(
          label: context.l10n.scenes_field_resume_time,
          value: _tempFilter.resumeTime,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(resumeTime: val),
          ),
        ),
        BooleanCriterionInput(
          label: 'Interactive',
          value: _tempFilter.interactive,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(interactive: val),
          ),
        ),
        IntCriterionInput(
          label: context.l10n.scenes_field_interactive_speed,
          value: _tempFilter.interactiveSpeed,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(interactiveSpeed: val),
          ),
        ),
      ],
    );
  }

  Widget _buildSystemSection() {
    return FilterSection(
      title: context.l10n.filter_group_system,
      children: [
        IntCriterionInput(
          label: context.l10n.scenes_field_id,
          value: _tempFilter.id,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(id: val)),
        ),
        IntCriterionInput(
          label: context.l10n.scenes_field_stash_id_count,
          value: _tempFilter.stashIdCount,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(stashIdCount: val),
          ),
        ),
        StashIdCriterionInput(
          value: _tempFilter.stashIdEndpoint,
          onChanged: (value) => setState(
            () => _tempFilter = _tempFilter.copyWith(stashIdEndpoint: value),
          ),
        ),
        CustomFieldsCriterionInput(
          value: _tempFilter.customFields,
          onChanged: (value) => setState(
            () => _tempFilter = _tempFilter.copyWith(customFields: value),
          ),
        ),
        StringCriterionInput(
          label: context.l10n.scenes_field_oshash,
          value: _tempFilter.oshash,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(oshash: val)),
        ),
        StringCriterionInput(
          label: context.l10n.scenes_field_checksum,
          value: _tempFilter.checksum,
          onChanged: (val) =>
              setState(() => _tempFilter = _tempFilter.copyWith(checksum: val)),
        ),
        _buildDuplicatedFilter(),
        BooleanCriterionInput(
          label: 'Has Markers',
          value: _tempFilter.hasMarkers,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(hasMarkers: val),
          ),
        ),
        MissingFieldCriterionInput(
          value: _tempFilter.isMissing,
          fields: const [
            'title',
            'code',
            'details',
            'director',
            'url',
            'date',
            'production_date',
            'rating',
            'cover',
            'galleries',
            'studio',
            'group',
            'performers',
            'tags',
            'stash_id',
          ],
          onChanged: (value) => setState(
            () => _tempFilter = _tempFilter.copyWith(isMissing: value),
          ),
        ),
        DateCriterionInput(
          label: context.l10n.scenes_field_created_at,
          value: _tempFilter.createdAt,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(createdAt: val),
          ),
        ),
        DateCriterionInput(
          label: context.l10n.scenes_field_updated_at,
          value: _tempFilter.updatedAt,
          onChanged: (val) => setState(
            () => _tempFilter = _tempFilter.copyWith(updatedAt: val),
          ),
        ),
      ],
    );
  }

  Widget _buildDuplicatedFilter() {
    final options = ['phash', 'stash_id', 'title', 'url'];
    return FilterField(
      label: context.l10n.scenes_duplicated,
      children: [
        Wrap(
          spacing: context.dimensions.spacingSmall / 2,
          children: options.map((opt) {
            final isSelected =
                _tempFilter.duplicated?.value.contains(opt) ?? false;
            return FilterChip(
              label: Text(opt.toUpperCase()),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  final current = List<String>.from(
                    _tempFilter.duplicated?.value ?? [],
                  );
                  if (selected) {
                    current.add(opt);
                  } else {
                    current.remove(opt);
                  }

                  if (current.isEmpty) {
                    _tempFilter = _tempFilter.copyWith(duplicated: null);
                  } else {
                    _tempFilter = _tempFilter.copyWith(
                      duplicated: MultiCriterion(value: current),
                    );
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildResolutionFilter() {
    final resolutions = ['FOUR_K', 'FULL_HD', 'STANDARD_HD', 'STANDARD'];
    final resolutionLabels = {
      'FOUR_K': context.l10n.resolution_filter_four_k,
      'FULL_HD': context.l10n.resolution_filter_full_hd,
      'STANDARD_HD': context.l10n.resolution_filter_standard_hd,
      'STANDARD': context.l10n.resolution_filter_standard,
    };
    return FilterField(
      label: context.l10n.images_resolution_title,
      children: [
        Wrap(
          spacing: context.dimensions.spacingSmall / 2,
          children: resolutions.map((res) {
            final isSelected =
                _tempFilter.resolutions?.value.contains(res) ?? false;
            return FilterChip(
              label: Text(resolutionLabels[res] ?? res),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  final current = List<String>.from(
                    _tempFilter.resolutions?.value ?? [],
                  );
                  if (selected) {
                    current.add(res);
                  } else {
                    current.remove(res);
                  }
                  _tempFilter = _tempFilter.copyWith(
                    resolutions: current.isEmpty
                        ? null
                        : MultiCriterion(value: current),
                  );
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildOrientationFilter() {
    final orientations = ['LANDSCAPE', 'PORTRAIT', 'SQUARE'];
    return FilterField(
      label: context.l10n.common_orientation,
      children: [
        Wrap(
          spacing: context.dimensions.spacingSmall / 2,
          children: orientations.map((ori) {
            final isSelected =
                _tempFilter.orientations?.value.contains(ori) ?? false;
            return FilterChip(
              label: Text(ori),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  final current = List<String>.from(
                    _tempFilter.orientations?.value ?? [],
                  );
                  if (selected) {
                    current.add(ori);
                  } else {
                    current.remove(ori);
                  }
                  _tempFilter = _tempFilter.copyWith(
                    orientations: current.isEmpty
                        ? null
                        : MultiCriterion(value: current),
                  );
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
