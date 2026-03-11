import '../../../../shared/models/tokens_model.dart';
import '../../../../shared/models/user_model.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  Future<({UserModel user, TokensModel tokens})> call({
    required String email,
    required String password,
  }) {
    return _repository.login(email: email, password: password);
  }
}
