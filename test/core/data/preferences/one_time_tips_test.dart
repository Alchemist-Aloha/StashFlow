import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/preferences/one_time_tips.dart';

void main() {
  Future<SharedPreferences> prefsWith(Map<String, Object> values) {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  test('nothing is pending before tips were ever armed', () async {
    final prefs = await prefsWith({});

    for (final tip in OneTimeTip.values) {
      expect(tip.isPending(prefs), isFalse, reason: tip.name);
      expect(tip.consume(prefs), isFalse, reason: tip.name);
    }
  });

  test('a tip added after the install armed tips is pending once', () async {
    final prefs = await prefsWith({
      for (final tip in OneTimeTip.values)
        if (tip != OneTimeTip.galleryImages) tip.key: false,
    });

    expect(OneTimeTip.sceneGrid.isPending(prefs), isFalse);
    expect(OneTimeTip.galleryImages.isPending(prefs), isTrue);
    expect(OneTimeTip.galleryImages.consume(prefs), isTrue);
    expect(OneTimeTip.galleryImages.isPending(prefs), isFalse);
    expect(OneTimeTip.galleryImages.consume(prefs), isFalse);
  });
}
