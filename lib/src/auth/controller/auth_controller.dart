import 'dart:async';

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
  final RxBool isResending = false.obs;
  final RxInt resendSeconds = 0.obs;
  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  Timer? _resendTimer;
  String otpCode = '';
  String verificationContact = '';
  String resetPasswordToken = '';
  OtpVerificationFlow otpFlow = OtpVerificationFlow.forgotPassword;

  void startResendTimer() {
    _resendTimer?.cancel();
    resendSeconds.value = 30;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds.value <= 1) {
        resendSeconds.value = 0;
        timer.cancel();
      } else {
        resendSeconds.value--;
      }
    });
  }

  Future<void> onLogin() async {
    if (!(loginFormKey.currentState?.validate() ?? false) || isLoading.value) {
      return;
    }

    final String contact = emailOrPhoneController.text.trim();
    isLoading.value = true;

    try {
      final Map<String, dynamic> res = await _authService.loginUser(
        emailPhone: contact,
        password: passwordController.text,
      );

      final Map<String, dynamic>? data = res['data'] as Map<String, dynamic>?;
      final Map<String, dynamic>? userJson =
          data?['userData'] as Map<String, dynamic>?;
      final UserModel? user = await _saveUser(userJson);

      final bool isVerified = data?['isUserVerified'] as bool? ??
          ((user?.isEmailVerified ?? false) ||(user?.isNumberVerified ?? false));

      if (!isVerified) {
        await _openVerifyOtp(contact, sendOtp: true);
        SnackbarHelper.showSuccess('Please verify your account.');
        return;
      }

      await _saveTokens(data, userJson);
      SnackbarHelper.showSuccess(
        res['message']?.toString() ?? 'User logged in successfully',
      );
      _goToNextStep(user?.signupStep ?? 1);
    } on ApiException catch (e) {
      SnackbarHelper.showError(e.message);
    } catch (_) {
      SnackbarHelper.showError('Unable to log in. Please try again.');
    } finally {
      isLoading.value = false;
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
      final UserModel? user = await _saveUser(userJson);

      SnackbarHelper.showSuccess(
        res['message']?.toString() ?? 'Please verify your account.',
      );

      final bool isVerified = data?['isUserVerified'] as bool? ?? false;
      if (isVerified) {
        await _saveTokens(data, userJson);
        _goToNextStep(user?.signupStep ?? 1);
      } else {
        await _openVerifyOtp(contact);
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

  Future<void> onSendCode() async {
    if (!(forgotPasswordFormKey.currentState?.validate() ?? false) ||
        isLoading.value) {
      return;
    }

    final String contact = forgotEmailController.text.trim();
    isLoading.value = true;

    try {
      final Map<String, dynamic> res = await _authService.forgotPassword(
        emailPhone: contact,
      );

      final Map<String, dynamic>? data = res['data'] as Map<String, dynamic>?;
      final String email = data?['email']?.toString().trim() ?? '';
      final String targetContact = email.isNotEmpty ? email : contact;

      otpFlow = OtpVerificationFlow.forgotPassword;
      otpCode = '';
      resetPasswordToken = '';
      verificationContact = targetContact;
      startResendTimer();

      SnackbarHelper.showSuccess(
        res['message']?.toString() ??
            'Please check your email for OTP verification',
      );

      Get.toNamed(
        AppRoutes.verifyOtp,
        arguments: <String, dynamic>{
          'flow': OtpVerificationFlow.forgotPassword,
          'contact': targetContact,
        },
      );
    } on ApiException catch (e) {
      SnackbarHelper.showError(e.message);
    } catch (_) {
      SnackbarHelper.showError('Unable to send OTP. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onVerifyOtp([
    OtpVerificationFlow? flow,
    String? contact,
  ]) async {
    final OtpVerificationFlow activeFlow = flow ?? otpFlow;
    final String code = otpCode.trim();
    if (code.length < 6) {
      SnackbarHelper.showError('Please enter the 6-digit verification code.');
      return;
    }

    final String emailPhone = _resolveOtpContact(activeFlow, contact);
    if (emailPhone.isEmpty || isLoading.value) {
      return;
    }

    isLoading.value = true;
    try {
      final bool isForgotPassword =
          activeFlow == OtpVerificationFlow.forgotPassword;
      final Map<String, dynamic> res = isForgotPassword
          ? await _authService.forgotVerifyOtp(
              emailPhone: emailPhone,
              otp: code,
            )
          : await _authService.verifyOtp(
              emailPhone: emailPhone,
              otp: code,
            );

      final Map<String, dynamic>? data = res['data'] as Map<String, dynamic>?;
      final Map<String, dynamic>? userJson =
          data?['user'] as Map<String, dynamic>?;

      SnackbarHelper.showSuccess(
        res['message']?.toString() ?? 'OTP verified successfully',
      );

      if (isForgotPassword) {
        resetPasswordToken =
            (data?['token'] ?? data?['reset_token'])?.toString().trim() ?? '';
        await _saveUser(userJson);
        Get.toNamed(
          AppRoutes.createNewPassword,
          arguments: <String, dynamic>{
            'token': resetPasswordToken,
            'contact': emailPhone,
          },
        );
        return;
      }

      await _saveTokens(data, userJson);
      final UserModel? user = await _saveUser(userJson);
      _goToNextStep(user?.signupStep ?? 1);
    } on ApiException catch (e) {
      SnackbarHelper.showError(e.message);
    } catch (_) {
      SnackbarHelper.showError('Unable to verify OTP. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<UserModel?> _saveUser(Map<String, dynamic>? userJson) async {
    if (userJson == null) return null;
    final UserModel user = UserModel.fromJson(userJson);
    currentUser.value = user;
    await _storage.setInt(StorageKeys.userId, user.id);
    return user;
  }

  Future<void> _saveTokens(
    Map<String, dynamic>? data,
    Map<String, dynamic>? userJson,
  ) async {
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
  }

  Future<void> _openVerifyOtp(String contact, {bool sendOtp = false}) async {
    otpFlow = OtpVerificationFlow.createAccount;
    otpCode = '';
    verificationContact = contact;

    if (sendOtp) {
      try {
        await _authService.resendOtp(emailPhone: contact);
      } catch (_) {}
    }

    startResendTimer();
    Get.toNamed(
      AppRoutes.verifyOtp,
      arguments: <String, dynamic>{
        'flow': OtpVerificationFlow.createAccount,
        'contact': contact,
      },
    );
  }

  void _goToNextStep(int signupStep) {
    if (signupStep <= 1) {
      Get.offAllNamed(AppRoutes.uploadProfile);
    } else if (signupStep == 2) {
      Get.offAllNamed(AppRoutes.uploadResume);
    } else if (signupStep == 3) {
      Get.offAllNamed(AppRoutes.profile);
    } else if (signupStep == 4) {
      Get.offAllNamed(AppRoutes.chooseVideo);
    } else {
      Get.offAllNamed(AppRoutes.home);
    }
  }

  String _resolveOtpContact(OtpVerificationFlow activeFlow, String? contact) {
    final String direct = (contact ?? '').trim();
    if (direct.isNotEmpty) {
      return direct;
    }
    final String stored = verificationContact.trim();
    if (stored.isNotEmpty) {
      return stored;
    }
    return activeFlow == OtpVerificationFlow.createAccount
        ? signupEmailController.text.trim()
        : forgotEmailController.text.trim();
  }

  Future<void> onResendOtp([
    OtpVerificationFlow? flow,
    String? contact,
  ]) async {
    if (resendSeconds.value > 0 || isResending.value || isLoading.value) {
      return;
    }

    final String emailPhone = _resolveOtpContact(flow ?? otpFlow, contact);
    if (emailPhone.isEmpty) {
      SnackbarHelper.showError('Email or phone number is missing.');
      return;
    }

    isResending.value = true;
    try {
      final Map<String, dynamic> res = await _authService.resendOtp(
        emailPhone: emailPhone,
      );
      final Map<String, dynamic>? userJson =
          (res['data'] as Map<String, dynamic>?)?['user']
              as Map<String, dynamic>?;
      final int? userId = (userJson?['id'] as num?)?.toInt();
      if (userId != null && userId > 0) {
        await _storage.setInt(StorageKeys.userId, userId);
      }

      SnackbarHelper.showSuccess(
        res['message']?.toString() ?? 'A new OTP has been sent.',
      );
      startResendTimer();
    } on ApiException catch (e) {
      SnackbarHelper.showError(e.message);
    } catch (_) {
      SnackbarHelper.showError('Unable to resend OTP. Please try again.');
    } finally {
      isResending.value = false;
    }
  }

  Future<void> onResetPassword([String? token, String? contact]) async {
    if (!(createPasswordFormKey.currentState?.validate() ?? false) ||
        isLoading.value) {
      return;
    }

    final String directToken = (token ?? '').trim();
    final String resetToken =
        directToken.isNotEmpty ? directToken : resetPasswordToken.trim();
    final String emailPhone =
        _resolveOtpContact(OtpVerificationFlow.forgotPassword, contact);

    if (resetToken.isEmpty) {
      SnackbarHelper.showError(
        'Reset session expired. Please verify your OTP again.',
      );
      return;
    }
    if (emailPhone.isEmpty) {
      SnackbarHelper.showError('Email or phone number is missing.');
      return;
    }

    isLoading.value = true;
    try {
      final Map<String, dynamic> res = await _authService.createNewPassword(
        resetToken: resetToken,
        emailPhone: emailPhone,
        newPassword: newPasswordController.text,
        confirmPassword: confirmNewPasswordController.text,
      );

      resetPasswordToken = '';
      otpCode = '';
      passwordController.clear();
      newPasswordController.clear();
      confirmNewPasswordController.clear();

      SnackbarHelper.showSuccess(
        res['message']?.toString() ??
            'Password reset successfully! Please login with new password',
      );
      Get.offAllNamed(AppRoutes.login);
    } on ApiException catch (e) {
      SnackbarHelper.showError(e.message);
    } catch (_) {
      SnackbarHelper.showError('Unable to reset password. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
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
