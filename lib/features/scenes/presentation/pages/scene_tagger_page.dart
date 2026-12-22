import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/scene_tagger_controller.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/tagger/tagger_controls.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/tagger/tagger_scene_card.dart';

import '../../../../core/data/preferences/shared_preferences_provider.dart';
import '../../../../core/data/repositories/graphql_saved_filter_repository.dart';
import '../../../../core/data/server_profiles/server_profiles_provider.dart';
import '../../../performers/presentation/providers/performer_list_provider.dart';
import '../../../setup/presentation/providers/stashbox_provider.dart';
import '../../domain/entities/scene.dart';
import '../../domain/entities/scene_saved_filter_config.dart';
import '../providers/scene_list_provider.dart';
import '../widgets/scene_tool_layout.dart';

class SceneTaggerPage extends ConsumerStatefulWidget {
  const SceneTaggerPage({super.key});

  @override
  ConsumerState<SceneTaggerPage> createState() => _SceneTaggerPageState();
}

class _SceneTaggerPageState extends ConsumerState<SceneTaggerPage> {
  final _searchController = TextEditingController();
  final _nextSceneFocus = FocusNode(debugLabel: 'Next tagger scene');
  late final _presetsFuture = ref
      .read(savedFilterRepositoryProvider)
      .findAll(mode: 'SCENES', fromRaw: SceneSavedFilterConfig.fromRaw);
  late final SceneTaggerController _tagger;

  @override
  void initState() {
    super.initState();
    _tagger = SceneTaggerController(
      readScenes: () => ref.read(sceneRepositoryProvider),
      readPerformers: () => ref.read(performerRepositoryProvider),
      onPerformersCreated: () => ref.invalidate(performerListProvider),
      preferences: ref.read(sharedPreferencesProvider),
      profileId: ref.read(activeProfileProvider)?.id,
      readQuery: () => _searchController.text,
    );
  }

  @override
  void dispose() {
    _tagger.dispose();
    _searchController.dispose();
    _nextSceneFocus.dispose();
    super.dispose();
  }

  void _focusAfterRemoval(BuildContext? cardContext) {
    final next = _tagger.nextSceneId;
    if (next == null) return;
    // Anchor the vacated slot before the lazy list lays out shorter cards.
    if (cardContext != null) unawaited(Scrollable.ensureVisible(cardContext));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _tagger.nextSceneId != next) return;
      final target = _nextSceneFocus.context;
      if (target == null || !target.mounted) return;
      _nextSceneFocus.requestFocus();
      unawaited(Scrollable.ensureVisible(target));
    });
  }

  Future<void> _applySelected(Scene scene, BuildContext cardContext) async {
    final outcome = await _tagger.applySelected(scene.id);
    if (!mounted || outcome == null) return;
    final String text;
    switch (outcome) {
      case TaggerApplySaved():
        _focusAfterRemoval(cardContext.mounted ? cardContext : null);
        text = context.l10n.saved_item(scene.title);
      case TaggerApplyFailed(:final error, :final pendingPerformer):
        final message = context.requestErrorMessage(error);
        text = context.l10n.failed_to_save(
          pendingPerformer == null ? message : '$pendingPerformer: $message',
        );
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final stashBoxesAsync = ref.watch(stashBoxEndpointsProvider);
    return ListenableBuilder(
      listenable: _tagger,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.scene_tagger),
            actions: [
              IconButton(
                tooltip: context.l10n.common_refresh,
                onPressed: _tagger.scraping
                    ? null
                    : () => _tagger.reload(resetPage: false),
                icon: const Icon(Icons.refresh_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SceneToolLayout(
            controlsBuilder: (isWide) => TaggerControls(
              tagger: _tagger,
              searchController: _searchController,
              presets: _tagger.mode == TaggerMode.currentPage
                  ? _presetsFuture
                  : null,
              stashBoxesAsync: stashBoxesAsync,
              showHeading: isWide,
            ),
            results: _buildResultsScaffold(context),
            configExpanded: _tagger.configExpanded,
            onToggleConfig: _tagger.toggleConfigExpanded,
            compactConfigHeightFactor: 0.48,
          ),
        );
      },
    );
  }

  Widget _buildResultsScaffold(BuildContext context) {
    final showPagination =
        _tagger.mode == TaggerMode.currentPage &&
        !_tagger.loadingScenes &&
        _tagger.loadError == null;
    return CustomScrollView(
      key: ValueKey('scene_tagger_results_${_tagger.mode.name}'),
      slivers: [
        if (showPagination)
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 8),
            sliver: SliverToBoxAdapter(
              child: KeyedSubtree(
                key: const ValueKey('scene_tagger_pagination_top'),
                child: _buildPaginationBar(),
              ),
            ),
          ),
        _buildResultSliver(context),
        if (showPagination)
          SliverPadding(
            padding: const EdgeInsets.only(top: 4, bottom: 24),
            sliver: SliverToBoxAdapter(
              child: KeyedSubtree(
                key: const ValueKey('scene_tagger_pagination_bottom'),
                child: _buildPaginationBar(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPaginationBar() {
    return SceneToolPaginationBar(
      page: _tagger.page,
      totalPages: _tagger.totalPages,
      onPrevious: _tagger.page > 1
          ? () => _tagger.goToPage(_tagger.page - 1)
          : null,
      onNext: _tagger.page < _tagger.totalPages
          ? () => _tagger.goToPage(_tagger.page + 1)
          : null,
    );
  }

  Widget _buildResultSliver(BuildContext context) {
    if (_tagger.loadError case final error?) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _ErrorBanner(
          message: context.requestErrorMessage(error.error),
          onRetry: error.retry,
        ),
      );
    }
    if (_tagger.loadingScenes) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final random = _tagger.mode == TaggerMode.randomUnorganized;
    final scenes = _tagger.visibleScenes;
    if (scenes.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: SceneToolEmptyResults(
          icon: Icons.manage_search_rounded,
          message: !random
              ? context.l10n.no_scenes_match_configuration
              : _tagger.hideUnmatched
              ? context.l10n.no_matched_scenes_yet
              : context.l10n.scenes_no_results_found,
        ),
      );
    }

    return SliverList.builder(
      itemCount: scenes.length,
      itemBuilder: (context, index) {
        final scene = scenes[index];
        return TaggerSceneCard(
          key: ValueKey('tagger_scene_${scene.id}'),
          scene: scene,
          result: _tagger.resultFor(scene.id),
          saving: _tagger.isSaving(scene.id),
          isPreviewActive: _tagger.activePreviewSceneId == scene.id,
          onOpen: () {
            // This page stays below the scene; its preview must not play on.
            _tagger.stopPreview();
            unawaited(context.push('/scene/${scene.id}'));
          },
          openFocus: _tagger.nextSceneId == scene.id ? _nextSceneFocus : null,
          onApply: (card) => _applySelected(scene, card),
          onSkip: (card) {
            _tagger.skip(scene.id);
            _focusAfterRemoval(card);
          },
          onCreatePerformersChanged: (create) =>
              _tagger.setCreatePerformers(scene.id, create),
          onSelectMatch: (index) => _tagger.selectMatch(scene.id, index),
          onToggleExpanded: () => _tagger.toggleExpanded(scene.id),
          onPreviewActivate: () => _tagger.activatePreview(scene.id),
        );
      },
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.errorContainer,
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 44,
              color: colors.onErrorContainer,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onErrorContainer),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.common_retry),
            ),
          ],
        ),
      ),
    );
  }
}
