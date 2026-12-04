import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/global_widgets/custom_button.dart';
import '../../../core/global_widgets/custom_text_field.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/auth_controller.dart';
import '../widgets/auth_screen_scaffold.dart';

class CreateNewPasswordScreen extends GetView<AuthController> {
  const CreateNewPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void goBack() {
      if (Navigator.of(context).canPop()) {
        Get.back();
      } else {
        Get.offNamed(AppRoutes.verifyOtp);
      }
    }

    return AuthScreenScaffold(
      title: 'Create new password',
      imagePath: 'assets/images/login_icon.svg',
      topSpace: 180,
      onBackTap: goBack,
      child: Form(
        key: controller.createPasswordFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Forgot password',
              textAlign: TextAlign.center,
              style: AppTextStyles.authTitle,
            ),
            const SizedBox(height: 10),
            const Text(
              'Create new password',
              textAlign: TextAlign.center,
              style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
            ),
            const SizedBox(height: 28),
            CustomTextField(
              controller: controller.newPasswordController,
              hintText: 'Enter new password',
              isPassword: true,
              textInputAction: TextInputAction.next,
              fillColor: AppColors.fieldBackground,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: controller.confirmNewPasswordController,
              hintText: 'Enter confirm password',
              isPassword: true,
              textInputAction: TextInputAction.done,
              fillColor: AppColors.fieldBackground,
              onFieldSubmitted: (_) => controller.onResetPassword(),
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Reset',
              onPressed: controller.onResetPassword,
            ),
          ],
        ),
      ),
    );
  }
}
