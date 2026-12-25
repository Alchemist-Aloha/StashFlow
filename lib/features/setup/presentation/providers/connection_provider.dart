import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql/client.dart';
import 'package:stash_app_flutter/core/data/graphql/graphql_exception.dart';

import '../../../../core/data/graphql/graphql_client.dart';
import '../../data/graphql/version.graphql.dart';
import '../../../../core/domain/entities/server_profile.dart';
import '../../../../core/utils/app_log_store.dart';

final connectionStatusProvider = FutureProvider.family
    .autoDispose<String, ServerProfile>(retry: (_, _) => null, (
      ref,
      profile,
    ) async {
      if (profile.baseUrl.isEmpty) {
        return 'Not Configured';
      }

      try {
        final client = await ref.watch(
          profileGraphqlClientProvider(profile).future,
        );
        final result = await client.query$GetVersion(
          Options$Query$GetVersion(fetchPolicy: FetchPolicy.networkOnly),
        );

        validateGraphQLResult(result);

        final version = result.parsedData?.version.version;
        return version ?? 'Unknown Version';
      } on Object catch (error, stackTrace) {
        AppLogStore.instance.addError(
          'callback',
          error,
          stackTrace,
          source: 'connection_provider',
        );
        rethrow;
      }
    });
