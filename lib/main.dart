import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection_container.dart';
import 'core/mock/mock_auth_server.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'shared/services/inactivity_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependency injection
  await configureDependencies();

  // Seed test user for mock server
  MockAuthInterceptor.seedTestUser();

  runApp(const AuthorizationApp());
}

class AuthorizationApp extends StatefulWidget {
  const AuthorizationApp({super.key});

  @override
  State<AuthorizationApp> createState() => _AuthorizationAppState();
}

class _AuthorizationAppState extends State<AuthorizationApp> {
  late final AuthBloc _authBloc;
  late final AppRouter _appRouter;
  late final InactivityService _inactivityService;

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>();

    _inactivityService = InactivityService(
      onTimeout: () {
        if (_authBloc.state is Authenticated) {
          _authBloc.add(const AutoLogout());
        }
      },
    );

    _appRouter = AppRouter(authBloc: _authBloc);

    // Check initial auth status
    _authBloc.add(const CheckAuthStatus());
  }

  @override
  void dispose() {
    _inactivityService.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _authBloc,
      child: InactivityDetector(
        inactivityService: _inactivityService,
        child: MaterialApp.router(
          title: 'Authorization System',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          routerConfig: _appRouter.router,
        ),
      ),
    );
  }
}
