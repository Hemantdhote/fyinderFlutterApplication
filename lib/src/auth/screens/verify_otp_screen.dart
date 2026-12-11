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
    final dynamic args = Get.arguments;
    final OtpVerificationFlow flow = args is OtpVerificationFlow
        ? args
        : (args is Map && args['flow'] is OtpVerificationFlow)
            ? args['flow'] as OtpVerificationFlow
            : controller.otpFlow;
    final bool isCreateAccount = flow == OtpVerificationFlow.createAccount;

    final String argContact =
        (args is Map ? args['contact']?.toString() : null) ?? '';
    final String forgotEmail = argContact.isNotEmpty
        ? argContact
        : controller.forgotEmailController.text.trim();
    final String signupContact = argContact.isNotEmpty
        ? argContact
        : controller.signupEmailController.text.trim();

    final String headerTitle = isCreateAccount? 'OTP Verification' : 'Verify code';
    final String headingTitle = isCreateAccount? 'OTP Verification' : 'Forgot password';
    final String subtitleText = isCreateAccount? 'Verify Your Account' : 'Verify code';
    final String descriptionText = isCreateAccount? (signupContact.contains('@')? "We've sent a 6-digit code to your email": "We've sent a 6-digit code to your phone number") : 'Enter the 6 digit code sent to';
    final String displayContact = isCreateAccount? (signupContact.isNotEmpty ? signupContact : '+918778945656') : (forgotEmail.isNotEmpty ? forgotEmail : 'Shivamgawali@gmail.com');

    void goBack() {
      if (Navigator.of(context).canPop()) {
        Get.back();
      } else {
        Get.offNamed(
          isCreateAccount ? AppRoutes.signup : AppRoutes.forgotPassword,
        );
      }
    }

    return AuthScreenScaffold(
      title: headerTitle,
      imagePath: 'assets/images/login_icon.svg',
      topSpace: 170,
      onBackTap: goBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            headingTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.authTitle,
          ),
          const SizedBox(height: 10),
          Text(
            subtitleText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            descriptionText,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isCreateAccount ? 14 : 16,
              fontWeight: isCreateAccount ? FontWeight.w500 : FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            displayContact,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 24),
          OtpInputRow(onChanged: (code) => controller.otpCode = code),
          const SizedBox(height: 28),
          Obx(
            () => CustomButton(
              text: 'Verify',
              isLoading: controller.isLoading.value,
              onPressed: () => controller.onVerifyOtp(
                flow,
                isCreateAccount ? signupContact : forgotEmail,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Obx(() {
            final int seconds = controller.resendSeconds.value;
            final bool enabled =
                seconds == 0 && !controller.isResending.value;

            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "I don't receive the code! ",
                  style: AppTextStyles.subtitle,
                ),
                GestureDetector(
                  onTap: enabled
                      ? () => controller.onResendOtp(
                            flow,
                            isCreateAccount ? signupContact : forgotEmail,
                          )
                      : null,
                  child: Text(
                    controller.isResending.value
                        ? 'Sending...'
                        : seconds > 0
                            ? 'Resend (${seconds}s)'
                            : 'Resend',
                    style: TextStyle(
                      color: enabled ? AppColors.accent : AppColors.disabled,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
