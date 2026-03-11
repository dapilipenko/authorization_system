import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../shared/models/user_model.dart';
import 'user_remote_datasource.dart';

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final DioClient _dioClient;

  UserRemoteDataSourceImpl({required DioClient dioClient})
    : _dioClient = dioClient;

  @override
  Future<UserModel> getProfile() async {
    try {
      final response = await _dioClient.get(ApiConstants.userProfile);
      final responseData = response.data as Map<String, dynamic>?;
      final userData = responseData?['user'] as Map<String, dynamic>?;

      if (userData == null) {
        throw ServerException(
          message:
              responseData?['error'] as String? ?? 'Invalid server response',
          statusCode: response.statusCode,
        );
      }

      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw ServerException(
        message: _extractErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<UserModel> updateProfile({String? name, String? avatarUrl}) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (avatarUrl != null) data['avatar_url'] = avatarUrl;

      final response = await _dioClient.put(
        ApiConstants.updateProfile,
        data: data,
      );
      final responseData = response.data as Map<String, dynamic>?;
      final userData = responseData?['user'] as Map<String, dynamic>?;

      if (userData == null) {
        throw ServerException(
          message:
              responseData?['error'] as String? ?? 'Invalid server response',
          statusCode: response.statusCode,
        );
      }

      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw ServerException(
        message: _extractErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dioClient.post(
        ApiConstants.changePassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
    } on DioException catch (e) {
      throw ServerException(
        message: _extractErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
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
