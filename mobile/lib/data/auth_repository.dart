import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_client.dart';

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
  final ApiClient api;

  AuthRepository({ApiClient? apiClient, FlutterSecureStorage? storage, Dio? dio})
      : api = apiClient ?? ApiClient(storage: storage, dio: dio);

  Future<bool> hasToken() => api.hasToken();

  Future<void> clearToken() => api.clearToken();

  AuthFailure _failure(Object error) {
    final failure = error is DomainFailure ? error : api.failure(error);
    return AuthFailure(failure.message, code: failure.code);
  }

  Future<T> _request<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      if (error is AuthFailure) rethrow;
      throw _failure(error);
    }
  }

  Future<AuthUser> _authResponse(Map<String, dynamic> data) async {
    final token = data['token'] as String;
    final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    await api.saveToken(token);
    return user;
  }

  Future<AuthUser> register({required String email, required String password, String? name}) => _request(
    () async => _authResponse(
      (await api.dio.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          ...?name == null ? null : {'name': name},
        },
      )).data as Map<String, dynamic>,
    ),
  );

  Future<AuthUser> login({required String email, required String password}) =>
      _request(() async => _authResponse((await api.dio.post('/auth/login', data: {'email': email, 'password': password})).data as Map<String, dynamic>));

  Future<AuthSessionInfo> sessionInfo() => _request(() async {
    if (!await api.hasToken()) {
      throw const AuthFailure('Belum ada sesi.', code: 'no_session');
    }
    final response = await api.dio.get('/auth/session');
    final data = response.data as Map<String, dynamic>;
    return AuthSessionInfo(
      user: AuthUser.fromJson(data['user'] as Map<String, dynamic>),
      session: AuthSession.fromJson(data['session'] as Map<String, dynamic>),
    );
  });

  Future<void> logout({bool allSessions = false}) => _request(() async {
    try {
      await api.dio.post(allSessions ? '/auth/logout-all' : '/auth/logout');
    } finally {
      await clearToken();
    }
  });

  Future<void> requestPasswordReset(String email) => _request(() async {
    await api.dio.post('/auth/password/forgot', data: {'email': email});
  });

  Future<void> resetPassword({required String token, required String newPassword}) => _request(() async {
    await api.dio.post('/auth/password/reset', data: {'token': token, 'new_password': newPassword});
  });

  Future<void> changePassword({required String currentPassword, required String newPassword}) => _request(() async {
    await api.dio.post('/auth/password/change', data: {'current_password': currentPassword, 'new_password': newPassword});
  });

  Future<void> requestEmailVerificationOtp(String email) => _request(() async {
    await api.dio.post('/auth/otp/request', data: {'email': email, 'purpose': 'email-verification'});
  });

  Future<AuthUser> verifyEmailOtp({required String email, required String code}) => _request(() async {
    final response = await api.dio.post(
      '/auth/otp/verify',
      data: {'email': email, 'code': code, 'purpose': 'email-verification'},
    );
    return AuthUser.fromJson(response.data as Map<String, dynamic>);
  });

  Future<AuthUser> updateProfile({required String name, required String email}) => _request(() async {
    final response = await api.dio.patch('/users/me', data: {'name': name, 'email': email});
    return AuthUser.fromJson(response.data as Map<String, dynamic>);
  });

  Future<String> googleAuthorizationUrl() => _request(() async {
    final response = await api.dio.post('/auth/google/authorize');
    return (response.data as Map<String, dynamic>)['authorization_url'] as String;
  });

  Future<AuthUser> exchangeGoogleCode(String code) => _request(() async {
    return _authResponse((await api.dio.post('/auth/google/exchange', data: {'code': code})).data as Map<String, dynamic>);
  });

  Future<List<AuthSession>> sessions() => _request(() async {
    final response = await api.dio.get('/auth/sessions');
    return (response.data as List<dynamic>).map((row) => AuthSession.fromJson(row as Map<String, dynamic>)).toList();
  });

  Future<void> revokeSession(String sessionId) => _request(() async {
    await api.dio.post('/auth/sessions/revoke', data: {'session_id': sessionId});
  });
}
