import '../../../../core/storage/token_storage.dart';
import '../../../../shared/models/tokens_model.dart';
import '../../../../shared/models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required TokenStorage tokenStorage,
  }) : _remoteDataSource = remoteDataSource,
       _tokenStorage = tokenStorage;

  @override
  Future<({UserModel user, TokensModel tokens})> login({
    required String email,
    required String password,
  }) async {
    final result = await _remoteDataSource.login(
      email: email,
      password: password,
    );

    await _tokenStorage.saveTokens(
      accessToken: result.tokens.accessToken,
      refreshToken: result.tokens.refreshToken,
      expiry: result.tokens.expiresAt,
    );

    return result;
  }

  @override
  Future<({UserModel user, TokensModel tokens})> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final result = await _remoteDataSource.register(
      email: email,
      password: password,
      name: name,
    );

    await _tokenStorage.saveTokens(
      accessToken: result.tokens.accessToken,
      refreshToken: result.tokens.refreshToken,
      expiry: result.tokens.expiresAt,
    );

    return result;
  }

  @override
  Future<TokensModel> refreshToken(String refreshToken) async {
    final tokens = await _remoteDataSource.refreshToken(refreshToken);

    await _tokenStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      expiry: tokens.expiresAt,
    );

    return tokens;
  }

  @override
  Future<void> logout() async {
    await _remoteDataSource.logout();
    await _tokenStorage.clearAll();
  }

  @override
  Future<bool> isAuthenticated() async {
    return await _tokenStorage.hasValidSession();
  }
}
