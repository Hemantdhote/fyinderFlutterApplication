import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/global_widgets/app_background_scaffold.dart';
import '../../../core/theme/app_colors.dart';
import '../controller/onboarding_controller.dart';
import '../widgets/onboarding_content.dart';

class OnboardingScreen extends GetView<OnboardingController> {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OnboardingController onboardingController = controller;

    return AppBackgroundScaffold(
      child: Column(
        children: [
          Expanded(
            flex: 37,
            child: SafeArea(
              bottom: false,
              child: Center(
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 175,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 63,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: SafeArea(
                top: false,
                child: OnboardingContent(
                  title: 'Explore Jobs That\nFit You',
                  subtitle:
                      'Fyinders connects you with jobs that match your skills and experience.',
                  illustrationAsset: 'assets/images/onboarding.svg',
                  buttonText: 'Get started',
                  onGetStarted: onboardingController.onGetStarted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
