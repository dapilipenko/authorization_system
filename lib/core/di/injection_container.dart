import 'package:get_it/get_it.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource_impl.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/refresh_token_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/main_feature/data/datasources/user_remote_datasource.dart';
import '../../features/main_feature/data/datasources/user_remote_datasource_impl.dart';
import '../../features/main_feature/data/repositories/user_repository_impl.dart';
import '../../features/main_feature/domain/repositories/user_repository.dart';
import '../../features/main_feature/domain/usecases/change_password_usecase.dart';
import '../../features/main_feature/domain/usecases/get_profile_usecase.dart';
import '../../features/main_feature/domain/usecases/update_profile_usecase.dart';
import '../../features/main_feature/presentation/bloc/profile_bloc.dart';
import '../../shared/services/biometric_service.dart';
import '../network/dio_client.dart';
import '../storage/token_storage.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // ──────────────── Core ────────────────

  // Storage
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage());

  // Network
  sl.registerLazySingleton<DioClient>(
    () => DioClient(tokenStorage: sl<TokenStorage>()),
  );

  // Services
  sl.registerLazySingleton<BiometricService>(() => BiometricService());

  // ──────────────── Auth Feature ────────────────

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(dioClient: sl<DioClient>()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      tokenStorage: sl<TokenStorage>(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => RegisterUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => LogoutUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => RefreshTokenUseCase(sl<AuthRepository>()));

  // BLoC
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: sl<LoginUseCase>(),
      registerUseCase: sl<RegisterUseCase>(),
      logoutUseCase: sl<LogoutUseCase>(),
      tokenStorage: sl<TokenStorage>(),
      biometricService: sl<BiometricService>(),
    ),
  );

  // ──────────────── Main Feature ────────────────

  // Data sources
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(dioClient: sl<DioClient>()),
  );

  // Repositories
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(remoteDataSource: sl<UserRemoteDataSource>()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetProfileUseCase(sl<UserRepository>()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(sl<UserRepository>()));
  sl.registerLazySingleton(() => ChangePasswordUseCase(sl<UserRepository>()));

  // BLoC
  sl.registerFactory<ProfileBloc>(
    () => ProfileBloc(
      getProfileUseCase: sl<GetProfileUseCase>(),
      updateProfileUseCase: sl<UpdateProfileUseCase>(),
      changePasswordUseCase: sl<ChangePasswordUseCase>(),
    ),
  );
}
