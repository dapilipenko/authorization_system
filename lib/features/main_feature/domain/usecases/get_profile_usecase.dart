import '../../../../shared/models/user_model.dart';
import '../repositories/user_repository.dart';

class GetProfileUseCase {
  final UserRepository _repository;

  GetProfileUseCase(this._repository);

  Future<UserModel> call() {
    return _repository.getProfile();
  }
}
