import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthUser {
  final String id;
  final String email;
  final String? name;
  final bool emailVerified;

  const AuthUser({required this.id, required this.email, this.name, required this.emailVerified});

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String,
    email: json['email'] as String,
    name: json['name'] as String?,
    emailVerified: json['email_verified'] as bool? ?? false,
  );
}

class AuthSession {
  final String id;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? userAgent;

  const AuthSession({required this.id, required this.createdAt, required this.expiresAt, this.userAgent});

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
    id: json['id'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
    expiresAt: DateTime.parse(json['expires_at'] as String),
    userAgent: json['user_agent'] as String?,
  );
}

class AuthSessionInfo {
  final AuthUser user;
  final AuthSession session;

  const AuthSessionInfo({required this.user, required this.session});
}

class AuthFailure implements Exception {
  final String message;
  final String? code;

  const AuthFailure(this.message, {this.code});

  @override
  String toString() => message;
}

class AuthRepository {
  static const _tokenKey = 'auth.session_token';
  static const _apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000',
  );

  final FlutterSecureStorage _storage;
  late final Dio _dio;
  String? _token;

  AuthRepository({FlutterSecureStorage? storage, Dio? dio}) : _storage = storage ?? const FlutterSecureStorage() {
    _dio =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: _apiBaseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ),
        );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          _token ??= await _storage.read(key: _tokenKey);
          if (_token != null) options.headers['Authorization'] = 'Bearer $_token';
          handler.next(options);
        },
      ),
    );
  }

  Future<void> _saveToken(String token) async {
    _token = token;
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> clearToken() async {
    _token = null;
    await _storage.delete(key: _tokenKey);
  }

  AuthFailure _failure(Object error) {
    if (error is DioException) {
      final body = error.response?.data;
      final payload = body is Map ? body['error'] : null;
      if (payload is Map) {
        final message = payload['message'] as String?;
        final code = payload['code'] as String?;
        if (message != null) return AuthFailure(message, code: code);
      }
      if (error.type == DioExceptionType.connectionTimeout || error.type == DioExceptionType.receiveTimeout) {
        return const AuthFailure('Server terlalu lama merespons. Coba lagi.');
      }
      if (error.response == null) {
        return const AuthFailure('Tidak bisa terhubung ke server. Periksa koneksi dan URL API.');
      }
    }
    return const AuthFailure('Terjadi kesalahan. Coba lagi.');
  }

  Future<T> _request<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      if (error is AuthFailure) rethrow;
      throw _failure(error);
    }
  }

  Future<AuthUser> _authResponse(Response<dynamic> response) async {
    final data = response.data as Map<String, dynamic>;
    final token = data['token'] as String;
    final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    await _saveToken(token);
    return user;
  }

  Future<AuthUser> register({required String email, required String password, String? name}) => _request(
    () async => _authResponse(
      await _dio.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          ...?name == null ? null : {'name': name},
        },
      ),
    ),
  );

  Future<AuthUser> login({required String email, required String password}) =>
      _request(() async => _authResponse(await _dio.post('/auth/login', data: {'email': email, 'password': password})));

  Future<AuthSessionInfo> sessionInfo() => _request(() async {
    final response = await _dio.get('/auth/session');
    final data = response.data as Map<String, dynamic>;
    return AuthSessionInfo(
      user: AuthUser.fromJson(data['user'] as Map<String, dynamic>),
      session: AuthSession.fromJson(data['session'] as Map<String, dynamic>),
    );
  });

  Future<void> logout({bool allSessions = false}) => _request(() async {
    try {
      await _dio.post(allSessions ? '/auth/logout-all' : '/auth/logout');
    } finally {
      await clearToken();
    }
  });

  Future<void> requestPasswordReset(String email) => _request(() async {
    await _dio.post('/auth/password/forgot', data: {'email': email});
  });

  Future<void> resetPassword({required String token, required String newPassword}) => _request(() async {
    await _dio.post('/auth/password/reset', data: {'token': token, 'new_password': newPassword});
  });

  Future<void> changePassword({required String currentPassword, required String newPassword}) => _request(() async {
    await _dio.post('/auth/password/change', data: {'current_password': currentPassword, 'new_password': newPassword});
  });

  Future<void> requestEmailVerificationOtp(String email) => _request(() async {
    await _dio.post('/auth/otp/request', data: {'email': email, 'purpose': 'email-verification'});
  });

  Future<AuthUser> verifyEmailOtp({required String email, required String code}) => _request(() async {
    final response = await _dio.post(
      '/auth/otp/verify',
      data: {'email': email, 'code': code, 'purpose': 'email-verification'},
    );
    return AuthUser.fromJson(response.data as Map<String, dynamic>);
  });

  Future<AuthUser> updateProfile({required String name, required String email}) => _request(() async {
    final response = await _dio.patch('/users/me', data: {'name': name, 'email': email});
    return AuthUser.fromJson(response.data as Map<String, dynamic>);
  });

  Future<String> googleAuthorizationUrl() => _request(() async {
    final response = await _dio.post('/auth/google/authorize');
    return (response.data as Map<String, dynamic>)['authorization_url'] as String;
  });

  Future<AuthUser> exchangeGoogleCode(String code) => _request(() async {
    return _authResponse(await _dio.post('/auth/google/exchange', data: {'code': code}));
  });

  Future<List<AuthSession>> sessions() => _request(() async {
    final response = await _dio.get('/auth/sessions');
    return (response.data as List<dynamic>).map((row) => AuthSession.fromJson(row as Map<String, dynamic>)).toList();
  });

  Future<void> revokeSession(String sessionId) => _request(() async {
    await _dio.post('/auth/sessions/revoke', data: {'session_id': sessionId});
  });
}
