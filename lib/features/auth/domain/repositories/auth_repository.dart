import '../../../../shared/models/tokens_model.dart';
import '../../../../shared/models/user_model.dart';

abstract class AuthRepository {
  Future<({UserModel user, TokensModel tokens})> login({
    required String email,
    required String password,
  });

  Future<({UserModel user, TokensModel tokens})> register({
    required String email,
    required String password,
    required String name,
  });

  Future<TokensModel> refreshToken(String refreshToken);

  Future<void> logout();

  Future<bool> isAuthenticated();
}
