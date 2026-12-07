import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/global_widgets/custom_button.dart';
import '../../../core/global_widgets/custom_text_field.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/profile_controller.dart';
import '../widgets/profile_step_scaffold.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void goBack() {
      if (Navigator.of(context).canPop()) {
        Get.back();
      } else {
        Get.offNamed(AppRoutes.uploadResume);
      }
    }

    return ProfileStepScaffold(
      headerTitle: 'Profile',
      currentStep: 4,
      totalSteps: 4,
      stepProgress: 0.75,
      whiteSheetTop: 100,
      onBackTap: goBack,
      child: Form(
        key: controller.profileFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Skills',
              textAlign: TextAlign.center,
              style: AppTextStyles.authTitle,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: controller.skillController,
                    hintText: 'Enter Skills',
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => controller.addSkill(),
                    fillColor: AppColors.fieldBackground,
                  ),
                ),
                const SizedBox(width: 10),
                CustomButton(
                  text: '+ Add',
                  width: null,
                  height: 54,
                  onPressed: controller.addSkill,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Obx(
              () => Wrap(
                spacing: 10,
                runSpacing: 10,
                children: controller.skills.map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.fieldBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          skill,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => controller.removeSkill(skill),
                          child: const Icon(
                            Icons.close,
                            size: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Education',
              textAlign: TextAlign.center,
              style: AppTextStyles.authTitle,
            ),
            const SizedBox(height: 16),
            _CustomDropdown(
              hint: 'Qualifications',
              selectedValue: controller.selectedQualification,
              items: ProfileController.qualificationOptions,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: controller.universityController,
              hintText: 'University name',
              fillColor: AppColors.fieldBackground,
            ),
            const SizedBox(height: 14),
            _CustomDropdown(
              hint: 'Degree',
              selectedValue: controller.selectedDegree,
              items: ProfileController.degreeOptions,
            ),
            const SizedBox(height: 14),
            _buildDateRow(
              context,
              controller.educationStartDateController,
              controller.educationEndDateController,
            ),
            const SizedBox(height: 28),
            const Text(
              'Work experience',
              textAlign: TextAlign.center,
              style: AppTextStyles.authTitle,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: controller.companyController,
              hintText: 'Company name',
              fillColor: AppColors.fieldBackground,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: controller.roleController,
              hintText: 'Role',
              fillColor: AppColors.fieldBackground,
            ),
            const SizedBox(height: 14),
            _buildDateRow(
              context,
              controller.workStartDateController,
              controller.workEndDateController,
            ),
            const SizedBox(height: 28),
            CustomButton(text: 'Next', onPressed: controller.onNextFromProfile),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRow(
    BuildContext context,
    TextEditingController startController,
    TextEditingController endController,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildDateField(
            context,
            'Start date',
            startController,
            validator: controller.validateStartDate,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildDateField(
            context,
            'End date',
            endController,
            minDateController: startController,
            validator: (value) =>
                controller.validateEndDate(value, startController),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(
    BuildContext context,
    String hint,
    TextEditingController dateController, {
    TextEditingController? minDateController,
    String? Function(String?)? validator,
  }) {
    return CustomTextField(
      controller: dateController,
      hintText: hint,
      readOnly: true,
      fillColor: AppColors.fieldBackground,
      validator: validator,
      onTap: () => controller.pickDate(
        context,
        dateController,
        minDateController: minDateController,
      ),
      suffixIcon: const Icon(
        Icons.calendar_today_outlined,
        size: 18,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _CustomDropdown extends StatefulWidget {
  const _CustomDropdown({
    required this.hint,
    required this.selectedValue,
    required this.items,
  });

  final String hint;
  final RxnString selectedValue;
  final List<String> items;

  @override
  State<_CustomDropdown> createState() => _CustomDropdownState();
}

class _CustomDropdownState extends State<_CustomDropdown> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  void _toggleDropdown() {
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    final RenderBox renderBox = context.findRenderObject()! as RenderBox;
    final Size size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (_) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _closeDropdown,
            ),
          ),
          Positioned(
            width: size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 6),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 220),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    // border: Border.all(color: AppColors.accent),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: widget.items.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.border,
                      ),
                      itemBuilder: (context, index) {
                        final String item = widget.items[index];
                        final bool isSelected =
                            widget.selectedValue.value == item;
                        return InkWell(
                          onTap: () {
                            widget.selectedValue.value = item;
                            _closeDropdown();
                          },
                          child: Container(
                            width: double.infinity,
                            color: isSelected
                                ? const Color(0xFFF6F7F9)
                                : AppColors.surface,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Text(
                              item,
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) {
      setState(() => _isOpen = false);
    }
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleDropdown,
        child: Obx(() {
          final String? value = widget.selectedValue.value;
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.fieldBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isOpen ? AppColors.accent : Colors.transparent,
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? widget.hint,
                    style: AppTextStyles.body.copyWith(
                      color: value == null
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  _isOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.primary,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
