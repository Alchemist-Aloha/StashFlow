import '../../../domain/entities/scraped_scene.dart';
import '../../../../../core/domain/entities/scraped/scraped_performer.dart';

class TaggerResult {
  TaggerResult.matches(this.matches, this.endpoint) : error = null;

  TaggerResult.error(this.error) : matches = null, endpoint = null;

  final String? endpoint;
  bool createPerformers = false;

  final List<ScrapedScene>? matches;
  final String? error;
}

Iterable<ScrapedPerformer> unmatchedPerformers(ScrapedScene scraped) =>
    scraped.performers.where(
      (performer) =>
          (performer.storedId?.trim().isEmpty ?? true) &&
          (performer.name?.trim().isNotEmpty ?? false),
    );

String performerLabel(ScrapedPerformer performer) {
  final name = performer.name!.trim();
  final qualifier = performer.disambiguation?.trim() ?? '';
  return qualifier.isEmpty ? name : '$name ($qualifier)';
}
