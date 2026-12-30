import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/preferences/shared_preferences_provider.dart';

/// A horizontally scrolling row on a details page. Names are persisted.
enum DetailStrip {
  scenes,
  galleries,
  images,
  chapters,
  performers,
  moreFromStudio,
  moreFromPerformers,
  moreFromFolder,
}

/// A details page with several strips, listed in their default order.
enum DetailStripPage {
  scene([
    DetailStrip.moreFromStudio,
    DetailStrip.moreFromPerformers,
    DetailStrip.galleries,
    DetailStrip.moreFromFolder,
  ]),
  performer([DetailStrip.scenes, DetailStrip.galleries, DetailStrip.images]),
  studio([DetailStrip.scenes, DetailStrip.galleries, DetailStrip.images]),
  tag([DetailStrip.scenes, DetailStrip.galleries, DetailStrip.images]),
  gallery([DetailStrip.chapters, DetailStrip.performers, DetailStrip.scenes]);

  const DetailStripPage(this.defaultOrder);

  final List<DetailStrip> defaultOrder;

  String get storageKey => 'detail_strip_order_$name';
}

final detailStripOrderProvider =
    NotifierProvider.family<
      DetailStripOrder,
      List<DetailStrip>,
      DetailStripPage
    >(DetailStripOrder.new);

/// The user's strip order for one details page.
class DetailStripOrder extends Notifier<List<DetailStrip>> {
  DetailStripOrder(this.page);

  final DetailStripPage page;

  @override
  List<DetailStrip> build() {
    final saved =
        ref.watch(sharedPreferencesProvider).getStringList(page.storageKey) ??
        const [];
    // Drops unknown names and appends strips missing from an older save.
    return {
      for (final name in saved)
        ...page.defaultOrder.where((strip) => strip.name == name),
      ...page.defaultOrder,
    }.toList();
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    final strips = List.of(state);
    strips.insert(newIndex, strips.removeAt(oldIndex));
    state = strips;
    await ref.read(sharedPreferencesProvider).setStringList(page.storageKey, [
      for (final strip in strips) strip.name,
    ]);
  }

  Future<void> reset() async {
    state = page.defaultOrder;
    await ref.read(sharedPreferencesProvider).remove(page.storageKey);
  }
}
