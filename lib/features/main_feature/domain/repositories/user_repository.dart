import '../../../../shared/models/user_model.dart';

abstract class UserRepository {
  Future<UserModel> getProfile();
  Future<UserModel> updateProfile({String? name, String? avatarUrl});
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
