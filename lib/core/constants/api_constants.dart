import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static String get baseUrl => dotenv.env['API_BASE_URL'] ?? '';

  static const String createUser = '/auth/create-user';
  static const String loginUser = '/auth/login-user';
  static const String forgotPassword = '/auth/forgot-password';
  static const String forgotVerifyOtp = '/auth/forgot/verify-otp';
  static const String createNewPassword = '/auth/create-new-password';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resendOtp = '/auth/resend-otp';
  static const String refreshToken = '/auth/refresh';
  static const String onboardUserProfile =
      '/seeker/profile/onboard-user-profile';
  static const String addResume = '/seeker/profile/add-resume';
}
