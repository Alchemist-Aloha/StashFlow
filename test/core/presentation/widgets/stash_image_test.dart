import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_flutter/core/presentation/widgets/stash_image.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  test('prefetch deduplication only tracks active work', () {
    final source = File('lib/core/presentation/widgets/stash_image.dart')
        .readAsStringSync();

    expect(source, contains('static final Set<String> _prefetching'));
    expect(source, contains('_prefetching.remove(dedupeKey);'));
    expect(source, isNot(contains('_prefetched')));
  });

  test('prefetch logs decode failures instead of reporting them', () {
    final source = File('lib/core/presentation/widgets/stash_image.dart')
        .readAsStringSync();

    // precacheImage reports failures to FlutterError unless given onError,
    // which fails integration tests on an undecodable screenshot.
    expect(
      source,
      contains('precacheImage(provider, context, onError: _logPrefetchError)'),
    );
  });

  test('prefetch uses a bounded FIFO queue', () {
    final source = File('lib/core/presentation/widgets/stash_image.dart')
        .readAsStringSync();

    expect(source, contains('Queue<Completer<void>>'));
    expect(source, contains('_prefetchWaiters.removeFirst().complete();'));
    expect(source, contains('defaultPrefetchDistance = 20'));
    expect(source, contains('_maxConcurrentPrefetch = 6'));
    expect(source, isNot(contains('Duration(milliseconds: 50)')));
  });

  test('image retries reset for new input and do not overlap', () {
    final source = File('lib/core/presentation/widgets/stash_image.dart')
        .readAsStringSync();

    expect(
      source,
      contains('void didUpdateWidget(_RetryingCachedImage oldWidget)'),
    );
    expect(source, contains('if (_retrying) return;'));
    expect(source, contains('generation == _retryGeneration'));
    expect(source, contains('retryBackoff = Duration(seconds: 30)'));
    expect(source, contains('maxBackoffEntries = 256'));
    expect(source, contains('_RetryingCachedImage.backOff(widget.imageUrl)'));
    expect(
      source,
      contains('_RetryingCachedImage.isBackedOff(widget.imageUrl)'),
    );
  });

  testWidgets('StashImage builds successfully with imageUrl', (
    WidgetTester tester,
  ) async {
    await pumpTestWidget(
      tester,
      child: const StashImage(imageUrl: 'https://example.com/image.jpg'),
    );
    await tester.pump();

    expect(find.byType(StashImage), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsOneWidget);
  });

  testWidgets('StashImage builds error widget when imageUrl is null', (
    WidgetTester tester,
  ) async {
    await pumpTestWidget(tester, child: const StashImage(imageUrl: null));
    await tester.pump();

    expect(find.byType(StashImage), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.byIcon(Icons.broken_image), findsOneWidget);
  });

  testWidgets('StashImage builds error widget when imageUrl is empty', (
    WidgetTester tester,
  ) async {
    await pumpTestWidget(tester, child: const StashImage(imageUrl: ''));
    await tester.pump();

    expect(find.byType(StashImage), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.byIcon(Icons.broken_image), findsOneWidget);
  });
}
