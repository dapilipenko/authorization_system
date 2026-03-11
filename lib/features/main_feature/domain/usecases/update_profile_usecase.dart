import '../../../../shared/models/user_model.dart';
import '../repositories/user_repository.dart';

class UpdateProfileUseCase {
  final UserRepository _repository;

  UpdateProfileUseCase(this._repository);

  Future<UserModel> call({String? name, String? avatarUrl}) {
    return _repository.updateProfile(name: name, avatarUrl: avatarUrl);
  }
}
