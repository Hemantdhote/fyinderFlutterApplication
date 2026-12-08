import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/storage_keys.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../../models/user_model.dart';
import '../../../services/api_service.dart';
import '../../../services/auth_service.dart';
import '../../../services/storage_service.dart';

enum OtpVerificationFlow {
  createAccount,
  forgotPassword,
}

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final StorageService _storage = Get.find<StorageService>();

  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> signupFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> forgotPasswordFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> createPasswordFormKey = GlobalKey<FormState>();

  final TextEditingController emailOrPhoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final TextEditingController signupEmailController = TextEditingController();
  final TextEditingController signupPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final TextEditingController forgotEmailController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmNewPasswordController =
      TextEditingController();

  final RxBool isLoading = false.obs;
  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  String otpCode = '';
  String verificationContact = '';
  OtpVerificationFlow otpFlow = OtpVerificationFlow.forgotPassword;

  void onLogin() {
    if (loginFormKey.currentState?.validate() ?? false) {
      Get.toNamed(AppRoutes.home);
    }
  }

  Future<void> onCreateAccount() async {
    if (!(signupFormKey.currentState?.validate() ?? false) || isLoading.value) {
      return;
    }

    final String contact = signupEmailController.text.trim();
    isLoading.value = true;

    try {
      final Map<String, dynamic> res = await _authService.createUser(
        emailPhone: contact,
        password: signupPasswordController.text,
      );

      final Map<String, dynamic>? data = res['data'] as Map<String, dynamic>?;
      final Map<String, dynamic>? userJson =
          data?['newUser'] as Map<String, dynamic>?;
      if (userJson != null) {
        final UserModel user = UserModel.fromJson(userJson);
        currentUser.value = user;
        await _storage.setInt(StorageKeys.userId, user.id);
      }

      otpFlow = OtpVerificationFlow.createAccount;
      otpCode = '';
      verificationContact = contact;

      SnackbarHelper.showSuccess(
        res['message']?.toString() ?? 'Please verify your account.',
      );

      final bool isVerified = data?['isUserVerified'] as bool? ?? false;
      if (isVerified) {
        Get.offAllNamed(AppRoutes.uploadProfile);
      } else {
        Get.toNamed(
          AppRoutes.verifyOtp,
          arguments: <String, dynamic>{
            'flow': OtpVerificationFlow.createAccount,
            'contact': contact,
          },
        );
      }
    } on ApiException catch (e) {
      SnackbarHelper.showError(e.message);
    } catch (_) {
      SnackbarHelper.showError('Unable to create account. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  void onForgotPassword() {
    Get.toNamed(AppRoutes.forgotPassword);
  }

  void onSignUp() {
    Get.toNamed(AppRoutes.signup);
  }

  void onGoogleLogin() {}

  void onAppleLogin() {}

  void onSendCode() {
    if (forgotPasswordFormKey.currentState?.validate() ?? true) {
      otpFlow = OtpVerificationFlow.forgotPassword;
      otpCode = '';
      Get.toNamed(
        AppRoutes.verifyOtp,
        arguments: OtpVerificationFlow.forgotPassword,
      );
    }
  }

  Future<void> onVerifyOtp([
    OtpVerificationFlow? flow,
    String? contact,
  ]) async {
    final OtpVerificationFlow activeFlow = flow ?? otpFlow;
    if (activeFlow != OtpVerificationFlow.createAccount) {
      Get.toNamed(AppRoutes.createNewPassword);
      return;
    }

    final String code = otpCode.trim();
    if (code.length < 6) {
      SnackbarHelper.showError('Please enter the 6-digit verification code.');
      return;
    }

    final String emailPhone = (contact ?? verificationContact).trim().isNotEmpty
        ? (contact ?? verificationContact).trim()
        : signupEmailController.text.trim();
    if (emailPhone.isEmpty || isLoading.value) {
      return;
    }

    isLoading.value = true;
    try {
      final Map<String, dynamic> res = await _authService.verifyOtp(
        emailPhone: emailPhone,
        otp: code,
      );

      final Map<String, dynamic>? data = res['data'] as Map<String, dynamic>?;
      final Map<String, dynamic>? userJson =
          data?['user'] as Map<String, dynamic>?;

      final String? accessToken =
          (data?['accessToken'] ?? userJson?['access_jwt']) as String?;
      final String? refreshToken =
          (data?['refreshToken'] ?? userJson?['refresh_jwt']) as String?;

      if (accessToken != null && accessToken.isNotEmpty) {
        await _storage.setString(StorageKeys.accessToken, accessToken);
      }
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _storage.setString(StorageKeys.refreshToken, refreshToken);
      }
      if (userJson != null) {
        final UserModel user = UserModel.fromJson(userJson);
        currentUser.value = user;
        await _storage.setInt(StorageKeys.userId, user.id);
      }

      SnackbarHelper.showSuccess(
        res['message']?.toString() ?? 'OTP verified successfully',
      );
      Get.offAllNamed(AppRoutes.uploadProfile);
    } on ApiException catch (e) {
      SnackbarHelper.showError(e.message);
    } catch (_) {
      SnackbarHelper.showError('Unable to verify OTP. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  void onResendOtp() {
    Get.snackbar(
      'Code Sent',
      'A new 6 digit verification code has been sent.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void onResetPassword() {
    if (createPasswordFormKey.currentState?.validate() ?? false) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void onClose() {
    emailOrPhoneController.dispose();
    passwordController.dispose();
    signupEmailController.dispose();
    signupPasswordController.dispose();
    confirmPasswordController.dispose();
    forgotEmailController.dispose();
    newPasswordController.dispose();
    confirmNewPasswordController.dispose();
    super.onClose();
  }
}
