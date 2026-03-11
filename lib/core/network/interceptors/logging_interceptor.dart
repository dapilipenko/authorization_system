import 'dart:developer' as developer;
import 'package:dio/dio.dart';

/// Interceptor that logs all HTTP requests, responses, and errors.
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log(
      '──────────────────────────────────────────\n'
      '➡️ REQUEST [${options.method}] ${options.uri}\n'
      '   Headers: ${options.headers}\n'
      '   Data: ${options.data}\n'
      '   Query: ${options.queryParameters}\n'
      '──────────────────────────────────────────',
      name: 'HTTP',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    developer.log(
      '──────────────────────────────────────────\n'
      '✅ RESPONSE [${response.statusCode}] ${response.requestOptions.uri}\n'
      '   Data: ${response.data}\n'
      '──────────────────────────────────────────',
      name: 'HTTP',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      '──────────────────────────────────────────\n'
      '❌ ERROR [${err.response?.statusCode}] ${err.requestOptions.uri}\n'
      '   Type: ${err.type}\n'
      '   Message: ${err.message}\n'
      '   Response: ${err.response?.data}\n'
      '──────────────────────────────────────────',
      name: 'HTTP',
    );
    handler.next(err);
  }
}
