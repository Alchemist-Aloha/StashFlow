import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/data/graphql/graphql_exception.dart';
import '../../../core/utils/app_log_store.dart';
import '../../../core/utils/l10n_extensions.dart';

/// Points to the debug log when a server request fails.
///
/// Silent while debug logging is off, since the log would then be empty.
class ServerErrorNotice extends StatefulWidget {
  const ServerErrorNotice({super.key, required this.child});

  final Widget child;

  @override
  State<ServerErrorNotice> createState() => _ServerErrorNoticeState();
}

class _ServerErrorNoticeState extends State<ServerErrorNotice> {
  late final StreamSubscription<void> _subscription;
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    _subscription = serverFailures.listen((_) => _show());
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }

  void _show() {
    // One notice covers a burst of failures.
    if (_showing || !AppLogStore.instance.isEnabled) return;
    _showing = true;
    unawaited(
      ScaffoldMessenger.of(context)
          .showSnackBar(
            SnackBar(content: Text(context.l10n.request_error_check_log)),
          )
          .closed
          .whenComplete(() => _showing = false),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
