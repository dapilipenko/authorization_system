import '../../../../shared/models/tokens_model.dart';
import '../repositories/auth_repository.dart';

class RefreshTokenUseCase {
  final AuthRepository _repository;

  RefreshTokenUseCase(this._repository);

  Future<TokensModel> call(String refreshToken) {
    return _repository.refreshToken(refreshToken);
  }
}
