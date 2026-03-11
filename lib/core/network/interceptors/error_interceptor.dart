import 'package:dio/dio.dart';
import '../../error/exceptions.dart';

/// Interceptor that maps HTTP errors to custom exceptions.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode;
    final data = err.response?.data;
    String message = 'An unexpected error occurred';

    if (data is Map<String, dynamic> && data.containsKey('error')) {
      message = data['error'] as String;
    } else if (err.message != null) {
      message = err.message!;
    }

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            error: ServerException(
              message: 'Connection timeout. Please try again.',
              statusCode: statusCode,
            ),
            type: err.type,
            response: err.response,
          ),
        );
        return;

      case DioExceptionType.connectionError:
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            error: ServerException(
              message: 'No internet connection.',
              statusCode: statusCode,
            ),
            type: err.type,
            response: err.response,
          ),
        );
        return;

      case DioExceptionType.badResponse:
        switch (statusCode) {
          case 400:
            handler.reject(
              DioException(
                requestOptions: err.requestOptions,
                error: ServerException(message: message, statusCode: 400),
                type: err.type,
                response: err.response,
              ),
            );
            return;
          case 401:
            handler.reject(
              DioException(
                requestOptions: err.requestOptions,
                error: UnauthorizedException(message: message),
                type: err.type,
                response: err.response,
              ),
            );
            return;
          case 403:
            handler.reject(
              DioException(
                requestOptions: err.requestOptions,
                error: ServerException(
                  message: 'Access denied.',
                  statusCode: 403,
                ),
                type: err.type,
                response: err.response,
              ),
            );
            return;
          case 404:
            handler.reject(
              DioException(
                requestOptions: err.requestOptions,
                error: ServerException(
                  message: 'Resource not found.',
                  statusCode: 404,
                ),
                type: err.type,
                response: err.response,
              ),
            );
            return;
          case 409:
            handler.reject(
              DioException(
                requestOptions: err.requestOptions,
                error: ServerException(message: message, statusCode: 409),
                type: err.type,
                response: err.response,
              ),
            );
            return;
          case 500:
            handler.reject(
              DioException(
                requestOptions: err.requestOptions,
                error: ServerException(
                  message: 'Server error. Please try again later.',
                  statusCode: 500,
                ),
                type: err.type,
                response: err.response,
              ),
            );
            return;
          default:
            handler.reject(
              DioException(
                requestOptions: err.requestOptions,
                error: ServerException(
                  message: message,
                  statusCode: statusCode,
                ),
                type: err.type,
                response: err.response,
              ),
            );
            return;
        }

      default:
        handler.next(err);
    }
  }
}
