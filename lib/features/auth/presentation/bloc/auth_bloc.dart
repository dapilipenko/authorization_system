import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../shared/services/biometric_service.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;
  final TokenStorage _tokenStorage;
  final BiometricService _biometricService;

  AuthBloc({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required LogoutUseCase logoutUseCase,
    required TokenStorage tokenStorage,
    required BiometricService biometricService,
  }) : _loginUseCase = loginUseCase,
       _registerUseCase = registerUseCase,
       _logoutUseCase = logoutUseCase,
       _tokenStorage = tokenStorage,
       _biometricService = biometricService,
       super(const AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<AutoLogout>(_onAutoLogout);
    on<BiometricLoginRequested>(_onBiometricLoginRequested);
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final hasSession = await _tokenStorage.hasValidSession();
      if (hasSession) {
        final rememberMe = await _tokenStorage.getRememberMe();
        if (rememberMe) {
          emit(
            Authenticated(
              user: UserModel(
                id: '',
                email: '',
                name: '',
                createdAt: DateTime.now(),
              ),
            ),
          );
        } else {
          await _tokenStorage.clearTokens();
          emit(const Unauthenticated());
        }
      } else {
        emit(const Unauthenticated());
      }
    } catch (e) {
      emit(const Unauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final result = await _loginUseCase(
        email: event.email,
        password: event.password,
      );

      await _tokenStorage.saveRememberMe(event.rememberMe);

      emit(Authenticated(user: result.user));
    } on ServerException catch (e) {
      emit(AuthError(message: e.message));
    } catch (e) {
      emit(AuthError(message: _extractErrorMessage(e)));
    }
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final result = await _registerUseCase(
        email: event.email,
        password: event.password,
        name: event.name,
      );

      emit(Authenticated(user: result.user));
    } on ServerException catch (e) {
      emit(AuthError(message: e.message));
    } catch (e) {
      emit(AuthError(message: _extractErrorMessage(e)));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _logoutUseCase();
    } catch (_) {
      await _tokenStorage.clearAll();
    }
    emit(const Unauthenticated());
  }

  Future<void> _onAutoLogout(AutoLogout event, Emitter<AuthState> emit) async {
    try {
      await _logoutUseCase();
    } catch (_) {
      await _tokenStorage.clearAll();
    }
    emit(const Unauthenticated());
  }

  Future<void> _onBiometricLoginRequested(
    BiometricLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final isAvailable = await _biometricService.isBiometricAvailable();
      if (!isAvailable) {
        emit(
          const AuthError(message: 'Biometric authentication is not available'),
        );
        return;
      }

      final isAuthenticated = await _biometricService.authenticate();
      if (!isAuthenticated) {
        emit(const AuthError(message: 'Biometric authentication failed'));
        return;
      }

      final hasSession = await _tokenStorage.hasValidSession();
      if (hasSession) {
        emit(
          Authenticated(
            user: UserModel(
              id: '',
              email: '',
              name: '',
              createdAt: DateTime.now(),
            ),
          ),
        );
      } else {
        emit(
          const AuthError(
            message: 'No saved session. Please login with credentials.',
          ),
        );
      }
    } catch (e) {
      emit(AuthError(message: _extractErrorMessage(e)));
    }
  }

  String _extractErrorMessage(dynamic error) {
    if (error is Exception) {
      return error.toString().replaceFirst('Exception: ', '');
    }
    return error.toString();
  }
}
