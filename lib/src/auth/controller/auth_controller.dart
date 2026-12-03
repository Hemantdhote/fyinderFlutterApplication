import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';

class AuthController extends GetxController {
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();

  final TextEditingController emailOrPhoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void onLogin() {
    if (loginFormKey.currentState?.validate() ?? false) {
      Get.offAllNamed(AppRoutes.home);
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

  @override
  void onClose() {
    emailOrPhoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
