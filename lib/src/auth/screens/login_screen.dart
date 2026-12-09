import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/global_widgets/custom_button.dart';
import '../../../core/global_widgets/custom_text_field.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../controller/auth_controller.dart';
import '../widgets/auth_screen_scaffold.dart';
import '../widgets/social_login_button.dart';

class LoginScreen extends GetView<AuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScreenScaffold(
      title: 'Log in',
      imagePath: 'assets/images/login_icon.svg',
      onBackTap: () {
        if (Navigator.of(context).canPop()) {
          Get.back();
        } else {
          Get.offNamed(AppRoutes.onboarding);
        }
      },
      child: Form(
        key: controller.loginFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Welcome back!',
              textAlign: TextAlign.center,
              style: AppTextStyles.authTitle,
            ),
            const SizedBox(height: 28),
            CustomTextField(
              controller: controller.emailOrPhoneController,
              hintText: 'Enter email/phone number',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              fillColor: AppColors.fieldBackground,
              validator: Validators.emailOrPhone,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: controller.passwordController,
              hintText: 'Enter password',
              isPassword: true,
              textInputAction: TextInputAction.done,
              fillColor: AppColors.fieldBackground,
              validator: Validators.password,
              onFieldSubmitted: (_) => controller.onLogin(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: controller.onForgotPassword,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Forgot password?',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Obx(
              () => CustomButton(
                text: 'Log in',
                isLoading: controller.isLoading.value,
                onPressed: controller.onLogin,
              ),
            ),
            const SizedBox(height: 24),
            SocialLoginSection(
              onGooglePressed: controller.onGoogleLogin,
              onApplePressed: controller.onAppleLogin,
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Don't have an account? ",
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                GestureDetector(
                  onTap: controller.onSignUp,
                  child: const Text(
                    'Sign up',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
