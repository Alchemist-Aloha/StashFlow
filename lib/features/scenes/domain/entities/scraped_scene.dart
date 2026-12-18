import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/domain/entities/scraped/scraped_tag.dart';
import '../../../../core/domain/entities/scraped/scraped_performer.dart';
import '../../../../core/domain/entities/scraped/scraped_studio.dart';

part 'scraped_scene.freezed.dart';
part 'scraped_scene.g.dart';

@freezed
abstract class ScrapedScene with _$ScrapedScene {
  const factory ScrapedScene({
    @JsonKey(name: 'remote_site_id') String? remoteSiteId,
    String? title,
    String? details,
    @Default([]) List<String> urls,
    DateTime? date,

    /// Duration reported by the scraper, in seconds.
    int? duration,
    @Default([]) List<ScrapedTag> tags,
    @Default([]) List<ScrapedPerformer> performers,
    String? image,
    @JsonKey(name: 'studio_id') String? studioId,
    ScrapedStudio? studio,
  }) = _ScrapedScene;

  factory ScrapedScene.fromJson(Map<String, dynamic> json) =>
      _$ScrapedSceneFromJson(json);
}
