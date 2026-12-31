import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stash_app_flutter/app/presentation/widgets/server_error_notice.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';
import 'package:stash_app_flutter/core/utils/app_log_store.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';

void main() {
  final log = AppLogStore.instance;
  const notice = 'Server error. Please check the debug log.';

  void fail(OperationException exception) => expect(
    () => validateGraphQLResult(
      QueryResult.unexecuted.copyWith(exception: exception),
    ),
    throwsA(isA<AppGraphQLException>()),
  );
  final serverError = OperationException(
    graphqlErrors: const [GraphQLError(message: 'boom')],
  );

  Future<void> pumpApp(WidgetTester tester, {required bool logging}) async {
    log.isEnabled = logging;
    addTearDown(() {
      log
        ..isEnabled = false
        ..clear();
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        builder: (_, child) => ServerErrorNotice(child: child!),
        home: const Scaffold(),
      ),
    );
  }

  testWidgets('shows one generic notice for a burst, then another later', (
    tester,
  ) async {
    await pumpApp(tester, logging: true);
    for (var i = 0; i < 3; i++) {
      fail(serverError);
    }
    await tester.pumpAndSettle();
    expect(find.text(notice), findsOneWidget);
    expect(find.textContaining('boom'), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text(notice), findsNothing);

    fail(serverError);
    await tester.pumpAndSettle();
    expect(find.text(notice), findsOneWidget);
  });

  testWidgets('stays silent when logging is off or no request was sent', (
    tester,
  ) async {
    await pumpApp(tester, logging: false);
    fail(serverError);
    await tester.pumpAndSettle();
    expect(find.text(notice), findsNothing);

    log.isEnabled = true;
    fail(
      OperationException(
        linkException: const ServerException(
          originalException: GraphQLConnectionFailure(
            GraphQLFailureKind.configuration,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(notice), findsNothing);
  });
}
