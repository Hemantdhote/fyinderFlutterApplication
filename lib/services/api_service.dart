import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response, FormData;

import '../core/constants/api_constants.dart';
import '../core/constants/storage_keys.dart';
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
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl.trim(),
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: const {'Accept': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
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
        onError: (error, handler) {
          if (kDebugMode) {
            debugPrint(
              'print erorr ${error.response?.statusCode} ${error.requestOptions.uri}: ${error.response?.data}',
            );
          }
          handler.next(error);
        },
      ),
    );
  }

  late final Dio _dio;
  final StorageService _storage = Get.find<StorageService>();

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
