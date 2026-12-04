import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/global_widgets/custom_button.dart';
import '../../../core/global_widgets/custom_text_field.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/auth_controller.dart';
import '../widgets/auth_screen_scaffold.dart';
import '../widgets/social_login_button.dart';

class SignupScreen extends GetView<AuthController> {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void goBackToLogin() {
      if (Navigator.of(context).canPop()) {
        Get.back();
      } else {
        Get.offNamed(AppRoutes.login);
      }
    }

    return AuthScreenScaffold(
      title: 'Sign up',
      imagePath: 'assets/images/login_icon.svg',
      onBackTap: goBackToLogin,
      child: Form(
        key: controller.signupFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Create your account',
              textAlign: TextAlign.center,
              style: AppTextStyles.authTitle,
            ),
            const SizedBox(height: 24),
            CustomTextField(
              controller: controller.signupEmailController,
              hintText: 'Enter email/phone number',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              fillColor: AppColors.fieldBackground,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: controller.signupPasswordController,
              hintText: 'Enter password',
              isPassword: true,
              textInputAction: TextInputAction.next,
              fillColor: AppColors.fieldBackground,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: controller.confirmPasswordController,
              hintText: 'Enter confirm password',
              isPassword: true,
              textInputAction: TextInputAction.done,
              fillColor: AppColors.fieldBackground,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Sign up',
              onPressed: controller.onCreateAccount,
            ),
            const SizedBox(height: 22),
            SocialLoginSection(
              onGooglePressed: controller.onGoogleLogin,
              onApplePressed: controller.onAppleLogin,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                GestureDetector(
                  onTap: goBackToLogin,
                  child: const Text(
                    'Log in',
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
