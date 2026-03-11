import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../shared/models/tokens_model.dart';
import '../../../../shared/models/user_model.dart';
import 'auth_remote_datasource.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient _dioClient;

  AuthRemoteDataSourceImpl({required DioClient dioClient})
    : _dioClient = dioClient;

  @override
  Future<({UserModel user, TokensModel tokens})> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );

      final responseData = response.data as Map<String, dynamic>?;
      final userData = responseData?['user'] as Map<String, dynamic>?;
      final tokensData = responseData?['tokens'] as Map<String, dynamic>?;

      if (userData == null || tokensData == null) {
        throw ServerException(
          message:
              responseData?['error'] as String? ?? 'Invalid server response',
          statusCode: response.statusCode,
        );
      }

      final user = UserModel.fromJson(userData);
      final tokens = TokensModel.fromJson(tokensData);

      return (user: user, tokens: tokens);
    } on DioException catch (e) {
      final errorMessage = _extractErrorMessage(e);
      throw ServerException(
        message: errorMessage,
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<({UserModel user, TokensModel tokens})> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.register,
        data: {'email': email, 'password': password, 'name': name},
      );

      final responseData = response.data as Map<String, dynamic>?;
      final userData = responseData?['user'] as Map<String, dynamic>?;
      final tokensData = responseData?['tokens'] as Map<String, dynamic>?;

      if (userData == null || tokensData == null) {
        throw ServerException(
          message:
              responseData?['error'] as String? ?? 'Invalid server response',
          statusCode: response.statusCode,
        );
      }

      final user = UserModel.fromJson(userData);
      final tokens = TokensModel.fromJson(tokensData);

      return (user: user, tokens: tokens);
    } on DioException catch (e) {
      final errorMessage = _extractErrorMessage(e);
      throw ServerException(
        message: errorMessage,
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<TokensModel> refreshToken(String refreshToken) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.refreshToken,
        data: {'refresh_token': refreshToken},
      );

      final responseData = response.data as Map<String, dynamic>?;
      final tokensData = responseData?['tokens'] as Map<String, dynamic>?;

      if (tokensData == null) {
        throw ServerException(
          message:
              responseData?['error'] as String? ?? 'Invalid server response',
          statusCode: response.statusCode,
        );
      }

      return TokensModel.fromJson(tokensData);
    } on DioException catch (e) {
      final errorMessage = _extractErrorMessage(e);
      throw ServerException(
        message: errorMessage,
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dioClient.post(ApiConstants.logout);
    } on DioException catch (_) {
      // Ignore logout errors — we clear tokens locally regardless
    }
  }

  String _extractErrorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data.containsKey('error')) {
      return data['error'] as String;
    }
    return e.message ?? 'An unexpected error occurred';
  }
}
