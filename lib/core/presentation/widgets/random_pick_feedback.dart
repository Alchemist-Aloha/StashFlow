import 'package:material_ui/material_ui.dart';

import '../../utils/app_log_store.dart';
import '../../utils/l10n_extensions.dart';

/// Runs a random button's [pick] and tells the user when it found nothing or
/// failed. Returns null then, and also when [context] is gone.
Future<T?> pickRandomWithFeedback<T extends Object>(
  BuildContext context,
  Future<T?> Function() pick, {
  required String emptyMessage,
}) async {
  String message;
  try {
    final picked = await pick();
    if (!context.mounted) return null;
    if (picked != null) return picked;
    message = emptyMessage;
  } on Object catch (error, stackTrace) {
    AppLogStore.instance.addError(
      'pickRandom',
      error,
      stackTrace,
      source: 'random_navigation',
    );
    if (!context.mounted) return null;
    message = context.requestErrorMessage(error);
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
  return null;
}
