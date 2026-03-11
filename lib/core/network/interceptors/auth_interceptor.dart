import 'package:dio/dio.dart';
import '../../storage/token_storage.dart';
import '../../../core/constants/api_constants.dart';

/// Interceptor that automatically adds Bearer token to request headers
/// and handles 401 errors by refreshing the token and retrying the request.
class AuthInterceptor extends Interceptor {
  final Dio _dio;
  final TokenStorage _tokenStorage;
  bool _isRefreshing = false;

  AuthInterceptor({required Dio dio, required TokenStorage tokenStorage})
    : _dio = dio,
      _tokenStorage = tokenStorage;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Don't add token to auth endpoints
    if (_isAuthEndpoint(options.path)) {
      handler.next(options);
      return;
    }

    final accessToken = await _tokenStorage.getAccessToken();
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 &&
        !_isAuthEndpoint(err.requestOptions.path) &&
        !_isRefreshing) {
      _isRefreshing = true;

      try {
        final refreshToken = await _tokenStorage.getRefreshToken();
        if (refreshToken == null) {
          _isRefreshing = false;
          await _tokenStorage.clearTokens();
          handler.reject(err);
          return;
        }

        // Attempt to refresh the token
        final response = await _dio.post(
          ApiConstants.refreshToken,
          data: {'refresh_token': refreshToken},
        );

        if (response.statusCode == 200 && response.data != null) {
          final responseData = response.data as Map<String, dynamic>?;
          final tokens = responseData?['tokens'] as Map<String, dynamic>?;

          if (tokens == null) {
            _isRefreshing = false;
            await _tokenStorage.clearTokens();
            handler.reject(err);
            return;
          }

          final newAccessToken = tokens['access_token'] as String;
          final newRefreshToken = tokens['refresh_token'] as String;
          final expiresAt = DateTime.parse(tokens['expires_at'] as String);

          await _tokenStorage.saveTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken,
            expiry: expiresAt,
          );

          // Retry the original request with the new token
          final retryOptions = err.requestOptions;
          retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';

          _isRefreshing = false;

          final retryResponse = await _dio.fetch(retryOptions);
          handler.resolve(retryResponse);
          return;
        }
      } catch (e) {
        _isRefreshing = false;
        await _tokenStorage.clearTokens();
        handler.reject(err);
        return;
      }

      _isRefreshing = false;
    }

    handler.next(err);
  }

  bool _isAuthEndpoint(String path) {
    return path.endsWith(ApiConstants.login) ||
        path.endsWith(ApiConstants.register) ||
        path.endsWith(ApiConstants.refreshToken);
  }
}
