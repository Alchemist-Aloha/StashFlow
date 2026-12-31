import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/features/related_entities/presentation/widgets/related_entities.dart';
import 'package:stash_app_flutter/l10n/app_localizations.dart';
import 'package:stash_app_flutter/features/related_entities/presentation/providers/related_entities_provider.dart';
import 'package:stash_app_flutter/core/presentation/providers/detail_strip_order.dart';
import 'package:stash_app_flutter/core/presentation/widgets/section_header.dart';
import 'package:stash_app_flutter/features/galleries/domain/entities/gallery.dart';
import 'package:stash_app_flutter/features/galleries/presentation/providers/entity_gallery_filter_scope.dart';
import 'package:stash_app_flutter/features/galleries/presentation/widgets/gallery_strip.dart';
import 'package:stash_app_flutter/features/groups/domain/entities/group.dart';
import 'package:stash_app_flutter/features/images/presentation/providers/entity_image_preview_provider.dart';
import 'package:stash_app_flutter/features/groups/presentation/pages/group_details_page.dart';
import 'package:stash_app_flutter/features/groups/presentation/providers/group_details_provider.dart';
import 'package:stash_app_flutter/features/performers/domain/entities/performer.dart';
import 'package:stash_app_flutter/features/performers/presentation/pages/performer_details_page.dart';
import 'package:stash_app_flutter/features/performers/presentation/providers/performer_details_provider.dart';
import 'package:stash_app_flutter/features/scenes/domain/entities/scene.dart';
import 'package:stash_app_flutter/features/scenes/presentation/providers/entity_media_filter_scope.dart';
import 'package:stash_app_flutter/features/scenes/presentation/widgets/scene_strip.dart';
import 'package:stash_app_flutter/features/studios/domain/entities/studio.dart';
import 'package:stash_app_flutter/features/studios/presentation/pages/studio_details_page.dart';
import 'package:stash_app_flutter/features/studios/presentation/providers/studio_details_provider.dart';
import 'package:stash_app_flutter/features/tags/domain/entities/tag.dart';
import 'package:stash_app_flutter/features/tags/presentation/pages/tag_details_page.dart';
import 'package:stash_app_flutter/features/tags/presentation/providers/tag_details_provider.dart';

import '../helpers/test_helpers.dart';

void main() {
  final scene = Scene(
    id: 'scene',
    title: 'Available scene',
    date: DateTime(2024),
    rating100: null,
    oCounter: 0,
    organized: false,
    interactive: false,
    resumeTime: null,
    playCount: 0,
    playDuration: null,
    files: const [],
    paths: const ScenePaths(screenshot: '', preview: '', stream: ''),
    urls: const [],
    studioId: null,
    studioName: null,
    studioImagePath: null,
    performerIds: const [],
    performerNames: const [],
    performerImagePaths: const [],
    tagIds: const [],
    tagNames: const [],
  );
  const gallery = Gallery(
    id: 'gallery',
    title: 'Available gallery',
    coverPath: '',
  );
  const performer = Performer(
    id: 'owner',
    name: 'Owner',
    urls: [],
    birthdate: null,
    aliasList: [],
    favorite: false,
    imagePath: null,
    sceneCount: 1,
    imageCount: 0,
    galleryCount: 1,
    groupCount: 0,
    tagIds: [],
    tagNames: [],
  );
  const studio = Studio(
    id: 'owner',
    name: 'Owner',
    sceneCount: 1,
    imageCount: 0,
    galleryCount: 1,
    performerCount: 0,
    favorite: false,
  );
  const tag = Tag(
    id: 'owner',
    name: 'Owner',
    sceneCount: 1,
    imageCount: 0,
    galleryCount: 1,
    performerCount: 0,
    favorite: false,
  );
  final cases = [
    (
      kind: EntityMediaFilterKind.performer,
      galleryKind: EntityGalleryFilterKind.performer,
      page: const PerformerDetailsPage(performerId: 'owner'),
      details: performerDetailsProvider('owner')
          .overrideWith((ref) => performer),
    ),
    (
      kind: EntityMediaFilterKind.studio,
      galleryKind: EntityGalleryFilterKind.studio,
      page: const StudioDetailsPage(studioId: 'owner'),
      details: studioDetailsProvider('owner').overrideWith((ref) => studio),
    ),
    (
      kind: EntityMediaFilterKind.tag,
      galleryKind: EntityGalleryFilterKind.tag,
      page: const TagDetailsPage(tagId: 'owner'),
      details: tagDetailsProvider('owner').overrideWith((ref) => tag),
    ),
    (
      kind: EntityMediaFilterKind.group,
      galleryKind: null,
      page: const GroupDetailsPage(groupId: 'owner'),
      details: groupDetailsProvider('owner').overrideWith(
        (ref) => const Group(id: 'owner', name: 'Owner', sceneCount: 1),
      ),
    ),
  ];

  for (final testCase in cases) {
    for (final hasMedia in [false, true]) {
      for (final hasGalleries
          in testCase.galleryKind == null ? [false] : [false, true]) {
        testWidgets(
          '${testCase.kind.name}: media=$hasMedia, galleries=$hasGalleries',
          (tester) async {
            // Keep every section in view so absence cannot pass due to lazy builds.
            tester.view.physicalSize = const Size(800, 2000);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await pumpTestWidget(
              tester,
              overrides: [
                testCase.details,
                relatedEntitiesProvider.overrideWith((ref, query) => []),
                entityMediaPreviewProvider(
                  testCase.kind,
                  'owner',
                ).overrideWith((ref) => hasMedia ? [scene] : []),
                if (testCase.galleryKind case final kind?)
                  entityGalleryPreviewProvider(
                    kind,
                    'owner',
                  ).overrideWith((ref) => hasGalleries ? [gallery] : []),
                if (testCase.galleryKind case final kind?)
                  entityImagePreviewProvider(
                    kind,
                    'owner',
                  ).overrideWith((ref) => []),
              ],
              child: testCase.page,
            );
            await tester.pumpAndSettle();

            expect(
              find.byType(SceneStrip),
              hasMedia ? findsOneWidget : findsNothing,
            );
            expect(
              find.widgetWithText(SectionHeader, 'Media'),
              hasMedia ? findsOneWidget : findsNothing,
            );
            expect(
              find.byType(GalleryStrip),
              hasGalleries ? findsOneWidget : findsNothing,
            );
            expect(
              find.widgetWithText(SectionHeader, 'Galleries'),
              hasGalleries ? findsOneWidget : findsNothing,
            );
            expect(find.text('No media found'), findsNothing);

            if (hasMedia && hasGalleries) {
              bool mediaFirst() =>
                  tester.getTopLeft(find.byType(SceneStrip)).dy <
                  tester.getTopLeft(find.byType(GalleryStrip)).dy;
              expect(mediaFirst(), isTrue);
              final page = DetailStripPage.values.byName(testCase.kind.name);
              await ProviderScope.containerOf(
                tester.element(find.byType(SceneStrip)),
              ).read(detailStripOrderProvider(page).notifier).reorder(0, 1);
              await tester.pumpAndSettle();
              expect(mediaFirst(), isFalse);
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('${testCase.kind.name}: loading and error remain recoverable', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final pending = Completer<List<Scene>>();
      var response = pending.future;
      final provider = entityMediaPreviewProvider(testCase.kind, 'owner');
      await pumpTestWidget(
        tester,
        overrides: [
          testCase.details,
          relatedEntitiesProvider.overrideWith((ref, query) => []),
          provider.overrideWith((ref) => response),
          if (testCase.galleryKind case final kind?)
            entityGalleryPreviewProvider(
              kind,
              'owner',
            ).overrideWith((ref) => []),
          if (testCase.galleryKind case final kind?)
            entityImagePreviewProvider(kind, 'owner').overrideWith((ref) => []),
        ],
        child: testCase.page,
      );
      await tester.pump();
      expect(find.widgetWithText(SectionHeader, 'Media'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      pending.completeError(StateError('preview failed'));
      await tester.pumpAndSettle();
      final failed = find.text(
        AppLocalizations.of(tester.element(find.byType(Scaffold).first))!
            .request_failed,
      );
      expect(failed, findsOneWidget);
      expect(find.widgetWithText(SectionHeader, 'Media'), findsOneWidget);

      response = Future.value([]);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );
      container.invalidate(provider);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(SectionHeader, 'Media'), findsNothing);
      expect(failed, findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  final loads = <Completer<void>>[];
  Future<T> later<T>(T value) {
    loads.add(Completer<void>());
    return loads.last.future.then((_) => value);
  }

  for (final (name, route, details, listed) in [
    (
      'performer',
      '/performers/performer/owner',
      performerDetailsProvider('owner')
          .overrideWith((ref) => later(performer.copyWith(name: 'Loaded'))),
      performer as Object,
    ),
    (
      'studio',
      '/studios/studio/owner',
      studioDetailsProvider('owner')
          .overrideWith((ref) => later(studio.copyWith(name: 'Loaded'))),
      studio,
    ),
    (
      'tag',
      '/tags/tag/owner',
      tagDetailsProvider('owner')
          .overrideWith((ref) => later(tag.copyWith(name: 'Loaded'))),
      tag,
    ),
    (
      'group',
      '/groups/group/owner',
      groupDetailsProvider('owner').overrideWith(
        (ref) => later(const Group(id: 'owner', name: 'Loaded', sceneCount: 1)),
      ),
      const Group(id: 'owner', name: 'Owner', sceneCount: 1),
    ),
  ]) {
    testWidgets('$name shows the list entry it was opened from', (
      tester,
    ) async {
      loads.clear();
      tester.view.physicalSize = const Size(1000, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Object? edited;
      await pumpTestWidget(
        tester,
        overrides: [
          details,
          entityMediaPreviewProvider.overrideWith((ref, _) => []),
          entityGalleryPreviewProvider.overrideWith((ref, _) => []),
          entityImagePreviewProvider.overrideWith((ref, _) => []),
          relatedEntitiesProvider.overrideWith(
            (ref, query) => [
              (
                id: 'owner',
                title: 'Open',
                subtitle: null,
                imagePath: null,
                route: route,
                entity: listed,
              ),
            ],
          ),
        ],
        child: const Scaffold(
          body: RelatedEntitiesSection(
            title: 'Related',
            fallbackIcon: Icons.link,
            query: (
              kind: RelatedEntityKind.groups,
              owner: RelatedEntityOwner.tag,
              id: '1',
            ),
          ),
        ),
        routes: [
          GoRoute(
            path: route,
            builder: (_, state) => switch (state.extra) {
              final Performer copy => PerformerDetailsPage(
                performerId: 'owner',
                listCopy: copy,
              ),
              final Studio copy => StudioDetailsPage(
                studioId: 'owner',
                listCopy: copy,
              ),
              final Tag copy => TagDetailsPage(tagId: 'owner', listCopy: copy),
              final Group copy => GroupDetailsPage(
                groupId: 'owner',
                listCopy: copy,
              ),
              _ => const SizedBox(),
            },
            routes: [
              GoRoute(
                path: 'edit',
                builder: (_, state) {
                  edited = state.extra;
                  return const Text('Editor');
                },
              ),
            ],
          ),
        ],
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(loads.single.isCompleted, isFalse);
      expect(find.text('Owner'), findsOneWidget);

      final edit = find.byKey(Key('${name}_action_edit'));
      final editable = edit.evaluate().isNotEmpty;
      if (editable) {
        await tester.tap(edit);
        await tester.pumpAndSettle();
        expect(edited, isNull, reason: 'the entry lacks fields to edit');
      }

      loads.single.complete();
      await tester.pumpAndSettle();
      if (editable) {
        expect((edited as dynamic).name, 'Loaded');
      } else {
        expect(find.text('Loaded'), findsOneWidget);
        expect(find.text('Owner'), findsNothing);
      }
    });
  }
}
