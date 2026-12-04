import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/global_widgets/custom_button.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/auth_controller.dart';
import '../widgets/auth_screen_scaffold.dart';
import '../widgets/otp_input_row.dart';

class VerifyOtpScreen extends GetView<AuthController> {
  const VerifyOtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String email = controller.forgotEmailController.text.trim();
    final String displayEmail =
        email.isNotEmpty ? email : 'Shivamgawali@gmail.com';

    void goBack() {
      if (Navigator.of(context).canPop()) {
        Get.back();
      } else {
        Get.offNamed(AppRoutes.forgotPassword);
      }
    }

    return AuthScreenScaffold(
      title: 'Verify code',
      imagePath: 'assets/images/login_icon.svg',
      topSpace: 170,
      onBackTap: goBack,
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
            'Verify code',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Enter the 6 digit code sent to',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            displayEmail,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 24),
          OtpInputRow(
            onChanged: (code) => controller.otpCode = code,
          ),
          const SizedBox(height: 28),
          CustomButton(
            text: 'Verify',
            onPressed: controller.onVerifyOtp,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "I don't receive the code! ",
                style: AppTextStyles.subtitle,
              ),
              GestureDetector(
                onTap: controller.onResendOtp,
                child: const Text(
                  'Resend',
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
    );
  }
}
