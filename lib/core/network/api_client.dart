import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../errors/app_exception.dart';
import '../storage/token_storage.dart';
import 'local_certificate_adapter_stub.dart'
    if (dart.library.io) 'local_certificate_adapter_io.dart';

final dioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  final timeout = Duration(seconds: config.timeoutSeconds);

  final dio = Dio(
    BaseOptions(
      baseUrl: config.apiBaseUrl.endsWith('/')
          ? config.apiBaseUrl
          : '${config.apiBaseUrl}/',
      connectTimeout: timeout,
      receiveTimeout: timeout,
      sendTimeout: timeout,
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  configureLocalCertificateAdapter(
    dio,
    config.apiBaseUrl,
    config.isDevelopment,
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStorage.readAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        if (options.data is FormData) {
          options.headers.remove('Content-Type');
        }
        handler.next(options);
      },
    ),
  );

  return dio;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});

class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

  Future<T> get<T>(String path, {Map<String, dynamic>? queryParameters}) async {
    return _send(() => _dio.get<T>(path, queryParameters: queryParameters));
  }

  Future<T> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _send(
      () => _dio.post<T>(path, data: data, queryParameters: queryParameters),
    );
  }

  Future<T> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _send(
      () => _dio.put<T>(path, data: data, queryParameters: queryParameters),
    );
  }

  Future<T> delete<T>(String path) async {
    return _send(() => _dio.delete<T>(path));
  }

  Future<void> deleteVoid(String path) async {
    await _sendVoid(() => _dio.delete<void>(path));
  }

  Future<T> _send<T>(Future<Response<T>> Function() request) async {
    try {
      final response = await request();
      return response.data as T;
    } on DioException catch (error) {
      final responseData = error.response?.data;
      final message =
          _extractMessage(responseData) ??
          error.message ??
          'Không thể kết nối đến API.';
      throw AppException(message, statusCode: error.response?.statusCode);
    }
  }

  Future<void> _sendVoid(Future<Response<void>> Function() request) async {
    try {
      await request();
    } on DioException catch (error) {
      final responseData = error.response?.data;
      final message =
          _extractMessage(responseData) ??
          error.message ??
          'KhÃ´ng thá»ƒ káº¿t ná»‘i Ä‘áº¿n API.';
      throw AppException(message, statusCode: error.response?.statusCode);
    }
  }

  String? _extractMessage(Object? data) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final messages = <String>[];
        for (final entry in errors.entries) {
          final field = entry.key.toString();
          final value = entry.value;
          if (value is List) {
            for (final item in value) {
              messages.add('$field: $item');
            }
          } else if (value != null) {
            messages.add('$field: $value');
          }
        }
        if (messages.isNotEmpty) return messages.join('\n');
      }

      final message = data['message'] ?? data['detail'] ?? data['title'];
      return message?.toString();
    }
    if (data is String && data.isNotEmpty) return data;
    return null;
  }
}
