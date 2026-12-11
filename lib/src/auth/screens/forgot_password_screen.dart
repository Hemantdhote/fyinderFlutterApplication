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

class ForgotPasswordScreen extends GetView<AuthController> {
  const ForgotPasswordScreen({super.key});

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
      title: 'Forget password',
      imagePath: 'assets/images/login_icon.svg',
      onBackTap: goBackToLogin,
      topSpace: 260,
      child: Form(
        key: controller.forgotPasswordFormKey,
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
              'Enter the email associated with your account.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomTextField(
              controller: controller.forgotEmailController,
              hintText: 'Enter email',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              fillColor: AppColors.fieldBackground,
              validator: Validators.emailOrPhone,
              onFieldSubmitted: (_) => controller.onSendCode(),
            ),
            const SizedBox(height: 24),
            Obx(
              () => CustomButton(
                text: 'Send code',
                isLoading: controller.isLoading.value,
                onPressed: controller.onSendCode,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
