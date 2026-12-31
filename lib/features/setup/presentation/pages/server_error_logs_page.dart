import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/data/services/server_error_logs.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/utils/l10n_extensions.dart';

/// Shows the logs saved in secure storage after server errors, newest first.
class ServerErrorLogsPage extends StatefulWidget {
  const ServerErrorLogsPage({super.key});

  @override
  State<ServerErrorLogsPage> createState() => _ServerErrorLogsPageState();
}

class _ServerErrorLogsPageState extends State<ServerErrorLogsPage> {
  late final Future<List<String>> _logs = _load();

  /// One item per line, so only visible lines are laid out; null is a divider.
  List<String?> _lines = const [];

  Future<List<String>> _load() async {
    final saved = await ServerErrorLogs.instance?.read() ?? const <String>[];
    final logs = saved.reversed.toList();
    _lines = [
      for (final log in logs) ...[...log.split('\n'), null],
    ];
    return logs;
  }

  Future<void> _copyAll(List<String> logs) async {
    await Clipboard.setData(ClipboardData(text: logs.join('\n\n')));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.settings_develop_logs_copied)),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<String>>(
    future: _logs,
    builder: (context, snapshot) {
      final logs = snapshot.data ?? const <String>[];
      return Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.settings_develop_saved_error_logs),
          actions: [
            IconButton(
              tooltip: context.l10n.common_copy_logs,
              icon: const Icon(Icons.copy_all_outlined),
              onPressed: logs.isEmpty ? null : () => _copyAll(logs),
            ),
          ],
        ),
        body: snapshot.connectionState != ConnectionState.done
            ? const Center(child: CircularProgressIndicator())
            : logs.isEmpty
            ? Center(
                child: Text(
                  snapshot.hasError
                      ? context.l10n.settings_develop_saved_error_logs_failed
                      : context.l10n.settings_develop_no_saved_error_logs,
                ),
              )
            : SelectionArea(
                child: ListView.builder(
                  padding: EdgeInsets.all(context.dimensions.spacingMedium),
                  itemCount: _lines.length,
                  itemBuilder: (context, index) => switch (_lines[index]) {
                    null => const Divider(),
                    final line => Text(
                      line,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: context.fontSizes.regular,
                        height: 1.3,
                      ),
                    ),
                  },
                ),
              ),
      );
    },
  );
}
