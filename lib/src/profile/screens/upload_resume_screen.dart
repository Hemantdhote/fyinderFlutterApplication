import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/global_widgets/custom_button.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/profile_controller.dart';
import '../widgets/profile_step_scaffold.dart';
import '../widgets/resume_upload_card.dart';

class UploadResumeScreen extends GetView<ProfileController> {
  const UploadResumeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void goBack() {
      if (Navigator.of(context).canPop()) {
        Get.back();
      } else {
        Get.offNamed(AppRoutes.uploadProfile);
      }
    }

    return Obx(() {
      final bool hasSelectedResume =
          controller.selectedResumeFile.value != null;

      return ProfileStepScaffold(
        headerTitle: 'Profile',
        currentStep: 3,
        totalSteps: 4,
        stepProgress: 0.50,
        onBackTap: goBack,
        whiteSheetTop: hasSelectedResume ? 540 : 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Upload Your Resume',
              textAlign: TextAlign.center,
              style: AppTextStyles.authTitle,
            ),
            const SizedBox(height: 10),
            Text(
              'We’ll extract your skills, education, and experience automatically',
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitle.copyWith(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 28),
            ResumeUploadCard(
              selectedResume: controller.selectedResumeFile.value,
              fileSizeText: controller.selectedResumeSizeText.value,
              onTapUpload: controller.pickResumeFile,
              onTapRemove: controller.removeResumeFile,
            ),
            const SizedBox(height: 44),
            CustomButton(
              text: 'Next',
              isLoading: controller.isLoading.value,
              onPressed: controller.onNextFromUploadResume,
            ),
          ],
        ),
      );
    });
  }
}
