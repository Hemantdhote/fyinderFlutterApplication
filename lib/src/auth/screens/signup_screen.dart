import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../core/global_widgets/app_background_scaffold.dart';
import '../../../core/global_widgets/custom_button.dart';
import '../../../core/global_widgets/custom_text_field.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/auth_controller.dart';
import '../widgets/auth_header.dart';
import '../widgets/social_login_button.dart';

class SignupScreen extends GetView<AuthController> {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AuthHeader(
              title: 'Log in',
              onBackPressed: () {
                if (Navigator.of(context).canPop()) {
                  Get.back();
                } else {
                  Get.offNamed(AppRoutes.onboarding);
                }
              },
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            top: 258,
                            child: Container(
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(28),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
                            child: Form(
                              key: controller.loginFormKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Center(
                                    child: SvgPicture.asset(
                                      'assets/images/login_icon.svg',
                                      height: 375,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Create your account',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.authTitle,
                                  ),
                                  const SizedBox(height: 28),
                                  CustomTextField(
                                    controller:
                                        controller.emailOrPhoneController,
                                    hintText: 'Enter email/phone number',
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    fillColor: AppColors.fieldBackground,
                                  ),
                                  const SizedBox(height: 16),
                                  CustomTextField(
                                    controller: controller.passwordController,
                                    hintText: 'Enter password',
                                    isPassword: true,
                                    textInputAction: TextInputAction.done,
                                    fillColor: AppColors.fieldBackground,
                                    onFieldSubmitted: (_) =>
                                        controller.onLogin(),
                                  ),
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: GestureDetector(
                                      onTap: controller.onForgotPassword,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 4,
                                        ),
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
                                  CustomButton(
                                    text: 'Log in',
                                    onPressed: controller.onLogin,
                                  ),
                                  const SizedBox(height: 24),
                                  Row(
                                    children: [
                                      const Expanded(
                                        child: Divider(
                                          color: AppColors.divider,
                                          thickness: 1,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Text(
                                          'or continue with',
                                          style: AppTextStyles.caption.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      const Expanded(
                                        child: Divider(
                                          color: AppColors.divider,
                                          thickness: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 22),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: SocialLoginButton(
                                          label: 'Google',
                                          icon: SvgPicture.asset(
                                            'assets/images/google.svg',
                                            width: 20,
                                            height: 20,
                                          ),
                                          onPressed: controller.onGoogleLogin,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: SocialLoginButton(
                                          label: 'Apple',
                                          icon: SvgPicture.asset(
                                            'assets/images/apple.svg',
                                            width: 20,
                                            height: 20,
                                          ),
                                          onPressed: controller.onAppleLogin,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 28),
                                  Center(
                                    child: Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          "Don't have an account? ",
                                          style:
                                              AppTextStyles.subtitle.copyWith(
                                            color: AppColors.textSecondary,
                                            fontSize: 14,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: controller.onLogin,
                                          child: const Text(
                                            'Sign in',
                                            style: TextStyle(
                                              color: AppColors.accent,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
