import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';
import '../../shared/models/tokens_model.dart';
import '../constants/api_constants.dart';
import '../storage/token_storage.dart';

/// Mock Auth Server that simulates backend authentication.
/// Intercepts Dio requests and returns mock responses.
class MockAuthInterceptor extends Interceptor {
  final TokenStorage _tokenStorage;

  MockAuthInterceptor({required TokenStorage tokenStorage})
    : _tokenStorage = tokenStorage;

  // In-memory user database
  static final Map<String, _UserRecord> _users = {};
  // Active refresh tokens
  static final Map<String, String> _refreshTokens = {}; // token -> userId
  // Active access tokens
  static final Map<String, _TokenInfo> _accessTokens = {}; // token -> info

  /// Auth endpoints that don't need a Bearer token.
  static bool _isAuthEndpoint(String uriPath) {
    return uriPath.endsWith(ApiConstants.login) ||
        uriPath.endsWith(ApiConstants.register) ||
        uriPath.endsWith(ApiConstants.refreshToken);
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // options.path may be the full URL when Dio resolves baseUrl,
    // so we compare using the URI path component.
    final uriPath = options.uri.path;

    // For protected endpoints, inject the stored access token into
    // the request headers so _validateToken() can find it.
    if (!_isAuthEndpoint(uriPath)) {
      final accessToken = await _tokenStorage.getAccessToken();
      if (accessToken != null) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }
    }

    bool _match(String endpoint) => uriPath.endsWith(endpoint);

    try {
      Response? mockResponse;

      if (_match(ApiConstants.register) && options.method == 'POST') {
        mockResponse = _handleRegister(options);
      } else if (_match(ApiConstants.login) && options.method == 'POST') {
        mockResponse = _handleLogin(options);
      } else if (_match(ApiConstants.refreshToken) &&
          options.method == 'POST') {
        mockResponse = _handleRefreshToken(options);
      } else if (_match(ApiConstants.logout) && options.method == 'POST') {
        mockResponse = _handleLogout(options);
      } else if (_match(ApiConstants.userProfile) && options.method == 'GET') {
        mockResponse = _handleGetProfile(options);
      } else if (_match(ApiConstants.updateProfile) &&
          options.method == 'PUT') {
        mockResponse = _handleUpdateProfile(options);
      } else if (_match(ApiConstants.changePassword) &&
          options.method == 'POST') {
        mockResponse = _handleChangePassword(options);
      }

      if (mockResponse != null) {
        if (mockResponse.statusCode != null &&
            mockResponse.statusCode! >= 400) {
          handler.reject(
            DioException(
              requestOptions: options,
              response: mockResponse,
              type: DioExceptionType.badResponse,
            ),
          );
        } else {
          handler.resolve(mockResponse);
        }
        return;
      }
    } catch (e) {
      handler.reject(
        DioException(
          requestOptions: options,
          response: Response(
            requestOptions: options,
            statusCode: 500,
            data: {'error': 'Internal server error: $e'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      return;
    }

    handler.next(options);
  }

  // --- Registration ---
  Response _handleRegister(RequestOptions options) {
    final data = options.data as Map<String, dynamic>;
    final email = data['email'] as String?;
    final password = data['password'] as String?;
    final name = data['name'] as String? ?? '';

    if (email == null || email.isEmpty) {
      return _errorResponse(options, 400, 'Email is required');
    }
    if (password == null || password.isEmpty) {
      return _errorResponse(options, 400, 'Password is required');
    }
    if (password.length < 8) {
      return _errorResponse(
        options,
        400,
        'Password must be at least 8 characters',
      );
    }

    if (_users.containsKey(email)) {
      return _errorResponse(options, 409, 'User already exists');
    }

    final userId = _generateId();
    _users[email] = _UserRecord(
      id: userId,
      email: email,
      password: password,
      name: name.isEmpty ? email.split('@').first : name,
      createdAt: DateTime.now(),
    );

    final tokens = _generateTokens(userId);

    return Response(
      requestOptions: options,
      statusCode: 201,
      data: {
        'message': 'Registration successful',
        'user': _users[email]!.toJson(),
        'tokens': tokens.toJson(),
      },
    );
  }

  // --- Login ---
  Response _handleLogin(RequestOptions options) {
    final data = options.data as Map<String, dynamic>;
    final email = data['email'] as String?;
    final password = data['password'] as String?;

    if (email == null || password == null) {
      return _errorResponse(options, 400, 'Email and password are required');
    }

    final user = _users[email];
    if (user == null || user.password != password) {
      return _errorResponse(options, 401, 'Invalid email or password');
    }

    final tokens = _generateTokens(user.id);

    return Response(
      requestOptions: options,
      statusCode: 200,
      data: {
        'message': 'Login successful',
        'user': user.toJson(),
        'tokens': tokens.toJson(),
      },
    );
  }

  // --- Refresh Token ---
  Response _handleRefreshToken(RequestOptions options) {
    final data = options.data as Map<String, dynamic>;
    final refreshToken = data['refresh_token'] as String?;

    if (refreshToken == null) {
      return _errorResponse(options, 400, 'Refresh token is required');
    }

    final userId = _refreshTokens[refreshToken];
    if (userId == null) {
      return _errorResponse(options, 401, 'Invalid refresh token');
    }

    // Remove old refresh token
    _refreshTokens.remove(refreshToken);

    final tokens = _generateTokens(userId);

    return Response(
      requestOptions: options,
      statusCode: 200,
      data: {'message': 'Token refreshed', 'tokens': tokens.toJson()},
    );
  }

  // --- Logout ---
  Response _handleLogout(RequestOptions options) {
    final authHeader = options.headers['Authorization'] as String?;
    if (authHeader != null && authHeader.startsWith('Bearer ')) {
      final token = authHeader.substring(7);
      _accessTokens.remove(token);
    }

    return Response(
      requestOptions: options,
      statusCode: 200,
      data: {'message': 'Logged out successfully'},
    );
  }

  // --- Get Profile ---
  Response _handleGetProfile(RequestOptions options) {
    final userId = _validateToken(options);
    if (userId == null) {
      return _errorResponse(options, 401, 'Unauthorized');
    }

    final user = _users.values.where((u) => u.id == userId).firstOrNull;
    if (user == null) {
      return _errorResponse(options, 404, 'User not found');
    }

    return Response(
      requestOptions: options,
      statusCode: 200,
      data: {'user': user.toJson()},
    );
  }

  // --- Update Profile ---
  Response _handleUpdateProfile(RequestOptions options) {
    final userId = _validateToken(options);
    if (userId == null) {
      return _errorResponse(options, 401, 'Unauthorized');
    }

    final data = options.data as Map<String, dynamic>;
    final userEntry = _users.entries
        .where((e) => e.value.id == userId)
        .firstOrNull;
    if (userEntry == null) {
      return _errorResponse(options, 404, 'User not found');
    }

    final user = userEntry.value;
    _users[userEntry.key] = _UserRecord(
      id: user.id,
      email: user.email,
      password: user.password,
      name: data['name'] as String? ?? user.name,
      avatarUrl: data['avatar_url'] as String? ?? user.avatarUrl,
      createdAt: user.createdAt,
    );

    return Response(
      requestOptions: options,
      statusCode: 200,
      data: {
        'message': 'Profile updated',
        'user': _users[userEntry.key]!.toJson(),
      },
    );
  }

  // --- Change Password ---
  Response _handleChangePassword(RequestOptions options) {
    final userId = _validateToken(options);
    if (userId == null) {
      return _errorResponse(options, 401, 'Unauthorized');
    }

    final data = options.data as Map<String, dynamic>;
    final currentPassword = data['current_password'] as String?;
    final newPassword = data['new_password'] as String?;

    if (currentPassword == null || newPassword == null) {
      return _errorResponse(
        options,
        400,
        'Current and new passwords are required',
      );
    }

    if (newPassword.length < 8) {
      return _errorResponse(
        options,
        400,
        'New password must be at least 8 characters',
      );
    }

    final userEntry = _users.entries
        .where((e) => e.value.id == userId)
        .firstOrNull;
    if (userEntry == null) {
      return _errorResponse(options, 404, 'User not found');
    }

    if (userEntry.value.password != currentPassword) {
      return _errorResponse(options, 400, 'Current password is incorrect');
    }

    _users[userEntry.key] = _UserRecord(
      id: userEntry.value.id,
      email: userEntry.value.email,
      password: newPassword,
      name: userEntry.value.name,
      avatarUrl: userEntry.value.avatarUrl,
      createdAt: userEntry.value.createdAt,
    );

    return Response(
      requestOptions: options,
      statusCode: 200,
      data: {'message': 'Password changed successfully'},
    );
  }

  // --- Helpers ---

  String? _validateToken(RequestOptions options) {
    final authHeader = options.headers['Authorization'] as String?;
    if (authHeader == null || !authHeader.startsWith('Bearer ')) {
      return null;
    }

    final token = authHeader.substring(7);
    final tokenInfo = _accessTokens[token];
    if (tokenInfo == null) return null;

    if (DateTime.now().isAfter(tokenInfo.expiresAt)) {
      _accessTokens.remove(token);
      return null;
    }

    return tokenInfo.userId;
  }

  TokensModel _generateTokens(String userId) {
    final accessToken = _generateToken();
    final refreshToken = _generateToken();
    final expiresAt = DateTime.now().add(
      Duration(minutes: ApiConstants.accessTokenExpiryMinutes),
    );

    _accessTokens[accessToken] = _TokenInfo(
      userId: userId,
      expiresAt: expiresAt,
    );
    _refreshTokens[refreshToken] = userId;

    return TokensModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
    );
  }

  String _generateToken() {
    final random = Random.secure();
    final values = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(values);
  }

  String _generateId() {
    final random = Random.secure();
    final values = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(values).replaceAll('=', '');
  }

  Response _errorResponse(
    RequestOptions options,
    int statusCode,
    String message,
  ) {
    return Response(
      requestOptions: options,
      statusCode: statusCode,
      data: {'error': message},
    );
  }

  /// Seed a test user for convenience
  static void seedTestUser() {
    const email = 'test@example.com';
    if (!_users.containsKey(email)) {
      _users[email] = _UserRecord(
        id: 'test-user-001',
        email: email,
        password: 'password123',
        name: 'Test User',
        createdAt: DateTime(2025, 1, 1),
      );
    }
  }

  /// Clear all data (for testing)
  static void reset() {
    _users.clear();
    _refreshTokens.clear();
    _accessTokens.clear();
  }
}

class _UserRecord {
  final String id;
  final String email;
  final String password;
  final String name;
  final String? avatarUrl;
  final DateTime createdAt;

  _UserRecord({
    required this.id,
    required this.email,
    required this.password,
    required this.name,
    this.avatarUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'avatar_url': avatarUrl,
    'created_at': createdAt.toIso8601String(),
  };
}

class _TokenInfo {
  final String userId;
  final DateTime expiresAt;

  _TokenInfo({required this.userId, required this.expiresAt});
}
