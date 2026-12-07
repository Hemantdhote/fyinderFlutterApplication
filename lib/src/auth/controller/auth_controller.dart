import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';

enum OtpVerificationFlow {
  createAccount,
  forgotPassword,
}

class AuthController extends GetxController {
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

  String otpCode = '';
  OtpVerificationFlow otpFlow = OtpVerificationFlow.forgotPassword;

  void onLogin() {
    if (loginFormKey.currentState?.validate() ?? false) {
      Get.toNamed(AppRoutes.home);
    }
  }

  void onCreateAccount() {
    if (signupFormKey.currentState?.validate() ?? false) {
      otpFlow = OtpVerificationFlow.createAccount;
      otpCode = '';
      Get.toNamed(
        AppRoutes.verifyOtp,
        arguments: OtpVerificationFlow.createAccount,
      );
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

  void onVerifyOtp([OtpVerificationFlow? flow]) {
    final OtpVerificationFlow activeFlow = flow ?? otpFlow;
    if (activeFlow == OtpVerificationFlow.createAccount) {
      Get.toNamed(AppRoutes.uploadProfile);
    } else {
      Get.toNamed(AppRoutes.createNewPassword);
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
