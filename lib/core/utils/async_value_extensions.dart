import 'package:flutter_riverpod/flutter_riverpod.dart';

extension AsyncValueFallback<T extends Object> on AsyncValue<T> {
  /// Shows [copy], such as a list's version of an item, until the first load
  /// finishes. A failed load still shows its error.
  AsyncValue<T> orWhileLoading(T? copy) =>
      copy != null && isLoading && !hasValue ? AsyncData(copy) : this;
}
