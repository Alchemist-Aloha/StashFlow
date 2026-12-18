import 'dart:async';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'media_download.dart';

/// Native cache transport. Cookies come only from the active profile's media
/// headers; this shared client must not retain sessions between profiles.
class DioImageClient extends http.BaseClient {
  final Dio _dio = mediaDio(
    options: BaseOptions(
      validateStatus: (status) =>
          status != null && status >= 200 && status < 500,
    ),
  );
  bool _closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (_closed) {
      throw http.ClientException('Image client is closed', request.url);
    }
    final cancelToken = CancelToken();
    if (request is http.Abortable) {
      unawaited(request.abortTrigger?.then((_) => cancelToken.cancel()));
    }

    try {
      final response = await _dio.requestUri<ResponseBody>(
        request.url,
        data: request.finalize(),
        cancelToken: cancelToken,
        options: Options(
          method: request.method,
          followRedirects: request.followRedirects,
          maxRedirects: request.maxRedirects,
          responseType: ResponseType.stream,
          headers: request.headers,
        ),
      );
      final body = response.data!;
      return http.StreamedResponse(
        body.stream.handleError(
          (Object error) => throw http.RequestAbortedException(request.url),
          test: (error) => error is DioException && CancelToken.isCancel(error),
        ),
        response.statusCode!,
        contentLength: body.contentLength < 0 ? null : body.contentLength,
        headers: response.headers.map.map(
          (name, values) => MapEntry(name, values.join(',')),
        ),
        request: request,
        isRedirect: response.isRedirect,
        reasonPhrase: response.statusMessage,
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        throw http.RequestAbortedException(request.url);
      }
      rethrow;
    }
  }

  @override
  void close() {
    _closed = true;
    _dio.close(force: true);
    super.close();
  }
}
