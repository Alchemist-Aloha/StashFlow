import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:graphql/client.dart' show OperationException;
import 'package:stash_app_flutter/l10n/app_localizations.dart';
import 'package:stash_app_flutter/l10n/app_localizations_en.dart';

import '../data/graphql/graphql_exception.dart';

/// App strings plus `material_ui` design-widget localizations.
///
/// Use this instead of `AppLocalizations.localizationsDelegates`: gen-l10n
/// still emits the SDK `flutter_localizations` delegates, which `material_ui`
/// widgets do not read.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension L10nX on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? AppLocalizationsEn();

  /// User-facing request failure; never displays a stack trace or HTTP body.
  String requestErrorMessage(Object? error) {
    while (error is ProviderException) {
      error = error.exception;
    }
    if (error is OperationException) error = normalizeGraphQLException(error);
    if (error is AppGraphQLException && error.serverDetail != null) {
      return error.serverDetail!;
    }
    return switch (error) {
      GraphQLConnectionFailure(kind: GraphQLFailureKind.timeout) =>
        l10n.request_timed_out,
      GraphQLConnectionFailure(kind: GraphQLFailureKind.network) =>
        l10n.request_network_failed,
      GraphQLConnectionFailure(kind: GraphQLFailureKind.unauthorized) =>
        l10n.request_access_denied,
      GraphQLConnectionFailure(kind: GraphQLFailureKind.configuration) =>
        l10n.to_get_started_configure_stash_server,
      GraphQLConnectionFailure(kind: GraphQLFailureKind.schema) =>
        l10n.request_invalid_response,
      GraphQLConnectionFailure(kind: GraphQLFailureKind.server) =>
        l10n.request_server_failed,
      _ => l10n.request_failed,
    };
  }
}
