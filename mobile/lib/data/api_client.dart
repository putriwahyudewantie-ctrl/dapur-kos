import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DomainFailure implements Exception {
  final String message;
  final String? code;
  final int? statusCode;
  final Map<String, dynamic>? details;

  const DomainFailure(this.message, {this.code, this.statusCode, this.details});

  @override
  String toString() => message;
}

class ApiClient {
  static const tokenKey = 'auth.session_token';
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000',
  );

  final FlutterSecureStorage _storage;
  late final Dio dio;
  String? _token;
  VoidCallback? onUnauthorized;

  ApiClient({FlutterSecureStorage? storage, Dio? dio})
      : _storage = storage ?? const FlutterSecureStorage() {
    this.dio = dio ??
        Dio(
          BaseOptions(
            baseUrl: apiBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 30),
          ),
        );
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          _token ??= await _storage.read(key: tokenKey);
          if (_token != null) options.headers['Authorization'] = 'Bearer $_token';
          handler.next(options);
        },
      ),
    );
  }

  Future<bool> hasToken() async {
    _token ??= await _storage.read(key: tokenKey);
    return _token != null && _token!.isNotEmpty;
  }

  Future<void> saveToken(String token) async {
    _token = token;
    await _storage.write(key: tokenKey, value: token);
  }

  Future<void> clearToken() async {
    _token = null;
    await _storage.delete(key: tokenKey);
  }

  DomainFailure failure(Object error) {
    if (error is DomainFailure) return error;
    if (error is DioException) {
      final status = error.response?.statusCode;
      final body = error.response?.data;
      final payload = body is Map ? body['error'] : null;
      if (payload is Map) {
        final message = payload['message'] as String?;
        if (message != null && message.isNotEmpty) {
          return DomainFailure(
            message,
            code: payload['code'] as String?,
            statusCode: status,
            details: payload['details'] is Map ? Map<String, dynamic>.from(payload['details'] as Map) : null,
          );
        }
      }
      if (status == 429) {
        return const DomainFailure('Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.', statusCode: 429);
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return const DomainFailure('Server terlalu lama merespons. Coba lagi.');
      }
      if (error.response == null) {
        return const DomainFailure('Tidak bisa terhubung ke server. Periksa koneksi dan URL API.');
      }
    }
    return const DomainFailure('Terjadi kesalahan. Coba lagi.');
  }

  Future<T> request<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 && _token != null) {
        onUnauthorized?.call();
      }
      throw failure(error);
    }
  }

  Future<List<dynamic>> getList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) =>
      request(() async {
        final response = await dio.get(path, queryParameters: queryParameters);
        return response.data as List<dynamic>;
      });

  Future<Map<String, dynamic>> getMap(String path) => request(() async {
        final response = await dio.get(path);
        return response.data as Map<String, dynamic>;
      });

  Options? _requestOptions(String? clientRequestId) => clientRequestId == null
      ? null
      : Options(headers: {'X-Client-Request-Id': clientRequestId});

  Future<Map<String, dynamic>> post(String path, {
    Object? data,
    String? clientRequestId,
  }) => request(() async {
        final response = await dio.post(
          path,
          data: data,
          options: _requestOptions(clientRequestId),
        );
        return response.data as Map<String, dynamic>;
      });

  Future<Map<String, dynamic>> patch(String path, {
    Object? data,
    String? clientRequestId,
  }) => request(() async {
        final response = await dio.patch(
          path,
          data: data,
          options: _requestOptions(clientRequestId),
        );
        return response.data as Map<String, dynamic>;
      });

  Future<List<dynamic>> postList(String path, {Object? data}) => request(() async {
        final response = await dio.post(path, data: data);
        return response.data as List<dynamic>;
      });

  Future<Map<String, dynamic>> put(String path, {
    Object? data,
    String? clientRequestId,
  }) => request(() async {
        final response = await dio.put(
          path,
          data: data,
          options: _requestOptions(clientRequestId),
        );
        return response.data as Map<String, dynamic>;
      });

  Future<void> delete(String path, {String? clientRequestId}) => request(() async {
        await dio.delete(path, options: _requestOptions(clientRequestId));
      });
}
