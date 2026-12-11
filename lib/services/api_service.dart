import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response, FormData;

import '../core/constants/api_constants.dart';
import '../core/constants/storage_keys.dart';
import '../core/routes/app_routes.dart';
import 'storage_service.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiService {
  ApiService() {
    final BaseOptions baseOptions = BaseOptions(
      baseUrl: ApiConstants.baseUrl.trim(),
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    );

    _dio = Dio(baseOptions);
    _refreshDio = Dio(baseOptions);

    _dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) {
          final String? token = _storage.getString(StorageKeys.accessToken);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          if (kDebugMode) {
            debugPrint('print dataa ${options.method} ${options.uri}');
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (kDebugMode) {
            debugPrint(
              'print erorr ${error.response?.statusCode} ${error.requestOptions.uri}: ${error.response?.data}',
            );
          }

          if (await _tryRefreshAndRetry(error, handler)) {
            return;
          }
          handler.next(error);
        },
      ),
    );
  }

  static const String _retriedKey = '_retried';
  static const Set<String> _noRefreshPaths = <String>{
    ApiConstants.loginUser,
    ApiConstants.createUser,
    ApiConstants.forgotPassword,
    ApiConstants.forgotVerifyOtp,
    ApiConstants.createNewPassword,
    ApiConstants.verifyOtp,
    ApiConstants.resendOtp,
    ApiConstants.refreshToken,
  };

  late final Dio _dio;
  late final Dio _refreshDio;
  final StorageService _storage = Get.find<StorageService>();

  Future<bool> _tryRefreshAndRetry(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions failedOptions = error.requestOptions;
    if (error.response?.statusCode != 401 ||
        failedOptions.extra[_retriedKey] == true ||
        _noRefreshPaths.contains(failedOptions.path)) {
      return false;
    }

    final String? storedRefreshToken =
        _storage.getString(StorageKeys.refreshToken);
    if (storedRefreshToken == null || storedRefreshToken.isEmpty) {
      return false;
    }

    final String? currentAccessToken =
        _storage.getString(StorageKeys.accessToken);
    final String? sentAuthHeader =
        failedOptions.headers['Authorization']?.toString();
    String? activeAccessToken;
    if (currentAccessToken != null &&
        currentAccessToken.isNotEmpty &&
        sentAuthHeader != 'Bearer $currentAccessToken') {
      activeAccessToken = currentAccessToken;
    } else {
      activeAccessToken = await _refreshAccessToken(storedRefreshToken);
    }

    if (activeAccessToken == null || activeAccessToken.isEmpty) {
      await _handleSessionExpired();
      return false;
    }

    try {
      failedOptions.extra[_retriedKey] = true;
      failedOptions.headers['Authorization'] = 'Bearer $activeAccessToken';
      final Response<dynamic> retriedResponse =
          await _refreshDio.fetch<dynamic>(failedOptions);
      handler.resolve(retriedResponse);
      return true;
    } on DioException catch (retryError) {
      handler.next(retryError);
      return true;
    }
  }

  Future<String?> _refreshAccessToken(String refreshToken) async {
    try {
      final Response<dynamic> response = await _refreshDio.post<dynamic>(
        ApiConstants.refreshToken,
        data: <String, dynamic>{'refresh_token': refreshToken},
        options: Options(contentType: 'application/json'),
      );

      final dynamic body = response.data;
      if (body is! Map<String, dynamic> || body['success'] == false) {
        return null;
      }

      final Map<String, dynamic>? data = body['data'] as Map<String, dynamic>?;
      final Map<String, dynamic>? userJson =
          data?['userData'] as Map<String, dynamic>?;

      final String? newAccessToken =
          (data?['accessToken'] ?? userJson?['access_jwt']) as String?;
      final String? newRefreshToken =
          (data?['refreshToken'] ?? userJson?['refresh_jwt']) as String?;

      if (newAccessToken == null || newAccessToken.isEmpty) {
        return null;
      }

      await _storage.setString(StorageKeys.accessToken, newAccessToken);
      if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
        await _storage.setString(StorageKeys.refreshToken, newRefreshToken);
      }
      return newAccessToken;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('print refresh error: $e');
      }
      return null;
    }
  }

  Future<void> _handleSessionExpired() async {
    await _storage.remove(StorageKeys.accessToken);
    await _storage.remove(StorageKeys.refreshToken);
    await _storage.remove(StorageKeys.userId);

    if (Get.key.currentState != null && Get.currentRoute != AppRoutes.login) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  Future<Map<String, dynamic>> request(
    String url, {
    String method = 'GET',
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool isMultipart = false,
  }) async {
    try {
      final Response<dynamic> response = await _dio.request<dynamic>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          method: method,
          contentType: isMultipart ? 'multipart/form-data' : 'application/json',
        ),
      );

      final dynamic body = response.data;
      if (body is Map<String, dynamic>) {
        if (body['success'] == false) {
          throw ApiException(
            body['message']?.toString() ?? 'Request failed.',
            statusCode: response.statusCode,
          );
        }
        return body;
      }
      return <String, dynamic>{'data': body};
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  ApiException _handleDioError(DioException e) {
    final dynamic data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return ApiException(
        data['message'].toString(),
        statusCode: e.response?.statusCode,
      );
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return ApiException('No internet connection. Please check your network.');
      default:
        return ApiException(
          'Something went wrong. Please try again.',
          statusCode: e.response?.statusCode,
        );
    }
  }
}
