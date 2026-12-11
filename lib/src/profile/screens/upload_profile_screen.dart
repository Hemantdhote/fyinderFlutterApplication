import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/global_widgets/custom_button.dart';
import '../../../core/global_widgets/custom_text_field.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/profile_controller.dart';
import '../widgets/image_source_bottom_sheet.dart';
import '../widgets/profile_image_upload_card.dart';
import '../widgets/profile_step_scaffold.dart';

class UploadProfileScreen extends GetView<ProfileController> {
  const UploadProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void goBack() {
      if (Navigator.of(context).canPop()) {
        Get.back();
      } else {
        Get.offNamed(AppRoutes.verifyOtp);
      }
    }

    return Obx(() {
      final bool hasSelectedImage =
          controller.selectedProfileImage.value != null;

      return ProfileStepScaffold(
        headerTitle: 'Profile',
        currentStep: 2,
        totalSteps: 4,
        stepProgress: 0.25,
        onBackTap: goBack,
        whiteSheetTop: hasSelectedImage ? 470 : 340,
        child: Form(
          key: controller.uploadProfileFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Upload profile pic',
                textAlign: TextAlign.center,
                style: AppTextStyles.authTitle,
              ),
              const SizedBox(height: 10),
              Text(
                'Upload a clear, professional-looking photo.',
                textAlign: TextAlign.center,
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 18,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              ProfileImageUploadCard(
                selectedImage: controller.selectedProfileImage.value,
                imageSizeText: controller.selectedImageSizeText.value,
                onTapUpload: () => ImageSourceBottomSheet.show(
                  context,
                  onSourceSelected: controller.pickProfileImage,
                ),
                onTapRemove: controller.removeProfileImage,
              ),
              const SizedBox(height: 24),
              CustomTextField(
                controller: controller.fullNameController,
                hintText: 'Enter full name',
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.done,
                fillColor: AppColors.fieldBackground,
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Please enter full name';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => controller.onNextFromUploadProfile(),
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Next',
                isLoading: controller.isLoading.value,
                onPressed: controller.onNextFromUploadProfile,
              ),
            ],
          ),
        ),
      );
    });
  }
}
