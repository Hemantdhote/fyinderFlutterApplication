import 'package:get/get.dart';

import '../core/constants/api_constants.dart';
import '../core/constants/app_constants.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _api = Get.find<ApiService>();

  Future<Map<String, dynamic>> createUser({
    required String emailPhone,
    required String password,
    String? fcmToken,
  }) {
    return _api.request(
      ApiConstants.createUser,
      method: 'POST',
      data: <String, dynamic>{
        'email_phone': emailPhone,
        'password': password,
        'role': AppConstants.roleJobSeeker,
        'fcm_token': fcmToken,
      },
    );
  }

  Future<Map<String, dynamic>> loginUser({
    required String emailPhone,
    required String password,
    String? fcmToken,
  }) {
    return _api.request(
      ApiConstants.loginUser,
      method: 'POST',
      data: <String, dynamic>{
        'email_phone': emailPhone,
        'password': password,
        'role': AppConstants.roleJobSeeker,
        'fcm_token': fcmToken,
      },
    );
  }

  Future<Map<String, dynamic>> forgotPassword({
    required String emailPhone,
  }) {
    return _api.request(
      ApiConstants.forgotPassword,
      method: 'POST',
      data: <String, dynamic>{
        'email_phone': emailPhone,
      },
    );
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String emailPhone,
    required String otp,
  }) {
    return _verifyOtpRequest(
      ApiConstants.verifyOtp,
      emailPhone: emailPhone,
      otp: otp,
    );
  }

  Future<Map<String, dynamic>> forgotVerifyOtp({
    required String emailPhone,
    required String otp,
  }) {
    return _verifyOtpRequest(
      ApiConstants.forgotVerifyOtp,
      emailPhone: emailPhone,
      otp: otp,
    );
  }

  Future<Map<String, dynamic>> createNewPassword({
    required String resetToken,
    required String emailPhone,
    required String newPassword,
    required String confirmPassword,
  }) {
    return _api.request(
      ApiConstants.createNewPassword,
      method: 'POST',
      data: <String, dynamic>{
        'reset_token': resetToken,
        'email_phone': emailPhone,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      },
    );
  }

  Future<Map<String, dynamic>> _verifyOtpRequest(
    String endpoint, {
    required String emailPhone,
    required String otp,
  }) {
    return _api.request(
      endpoint,
      method: 'POST',
      data: <String, dynamic>{
        'email_phone': emailPhone,
        'otp': otp,
      },
    );
  }

  Future<Map<String, dynamic>> resendOtp({
    required String emailPhone,
  }) {
    return _api.request(
      ApiConstants.resendOtp,
      method: 'POST',
      data: <String, dynamic>{
        'email_phone': emailPhone,
      },
    );
  }

  Future<Map<String, dynamic>> refreshToken({
    required String refreshToken,
  }) {
    return _api.request(
      ApiConstants.refreshToken,
      method: 'POST',
      data: <String, dynamic>{
        'refresh_token': refreshToken,
      },
    );
  }
}
