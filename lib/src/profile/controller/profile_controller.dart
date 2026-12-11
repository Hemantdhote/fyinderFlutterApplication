import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../../services/api_service.dart';
import '../../../services/profile_service.dart';

class ProfileController extends GetxController {
  final ProfileService _profileService = Get.find<ProfileService>();
  static const int maxResumeSizeBytes = 5 * 1024 * 1024;
  static const List<String> qualificationOptions = [
    'High School',
    'Bachelor’s',
    'Master’s',
    'PhD',
    'Diploma',
  ];
  static const List<String> degreeOptions = [
    'B.Tech',
    'B.Sc',
    'B.A',
    'M.Tech',
    'MBA',
    'Other',
  ];

  final GlobalKey<FormState> uploadProfileFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> profileFormKey = GlobalKey<FormState>();
  bool _profileSubmitted = false;

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController skillController = TextEditingController();
  final TextEditingController universityController = TextEditingController();
  final TextEditingController educationStartDateController =
      TextEditingController();
  final TextEditingController educationEndDateController =
      TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController roleController = TextEditingController();
  final TextEditingController workStartDateController = TextEditingController();
  final TextEditingController workEndDateController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  final RxBool isLoading = false.obs;
  final Rxn<XFile> selectedProfileImage = Rxn<XFile>();
  final RxString selectedImageSizeText = ''.obs;

  final Rxn<PlatformFile> selectedResumeFile = Rxn<PlatformFile>();
  final RxString selectedResumeSizeText = ''.obs;

  final RxList<String> skills = <String>[
    'User Research',
    'User Flows',
    'Design Systems',
    'UI Design',
  ].obs;
  final RxnString selectedQualification = RxnString();
  final RxnString selectedDegree = RxnString();

  Future<void> pickProfileImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (pickedFile == null) {
        return;
      }

      if (!_isSupportedImageFormat(pickedFile)) {
        Get.snackbar(
          'Unsupported Format',
          'Only .png and .jpg formats are supported.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final int bytes = await pickedFile.length();
      selectedProfileImage.value = pickedFile;
      selectedImageSizeText.value = _formatFileSize(bytes);
    } catch (_) {
      Get.snackbar(
        'Error',
        'Unable to pick image right now. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void removeProfileImage() {
    selectedProfileImage.value = null;
    selectedImageSizeText.value = '';
  }

  Future<void> onNextFromUploadProfile() async {
    final bool isFormValid =
        uploadProfileFormKey.currentState?.validate() ?? false;
    if (!isFormValid || isLoading.value) {
      return;
    }

    final XFile? image = selectedProfileImage.value;
    if (image == null) {
      SnackbarHelper.showError('Please upload a profile picture to continue.');
      return;
    }

    isLoading.value = true;
    try {
      final Map<String, dynamic> res = await _profileService.onboardUserProfile(
        fullName: fullNameController.text.trim(),
        imagePath: image.path,
      );

      SnackbarHelper.showSuccess(
        res['message']?.toString() ?? 'Profile updated successfully',
      );
      Get.toNamed(AppRoutes.uploadResume);
    } on ApiException catch (e) {
      SnackbarHelper.showError(e.message);
    } catch (_) {
      SnackbarHelper.showError('Unable to update profile. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickResumeFile() async {
    try {
      final PlatformFile? pickedFile = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'doc', 'docx'],
      );

      if (pickedFile == null) {
        return;
      }

      if (!_isSupportedResumeFormat(pickedFile)) {
        Get.snackbar(
          'Unsupported Format',
          'Only .pdf, .doc, and .docx formats are supported.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final int bytes = await pickedFile.length() ?? 0;
      if (bytes > maxResumeSizeBytes) {
        Get.snackbar(
          'File Too Large',
          'File must be under 5MB.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      selectedResumeFile.value = pickedFile;
      selectedResumeSizeText.value = _formatFileSize(bytes);
    } catch (_) {
      Get.snackbar(
        'Error',
        'Unable to pick resume right now. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void removeResumeFile() {
    selectedResumeFile.value = null;
    selectedResumeSizeText.value = '';
  }

  Future<void> onNextFromUploadResume() async {
    if (isLoading.value) {
      return;
    }

    final PlatformFile? resume = selectedResumeFile.value;
    if (resume == null) {
      SnackbarHelper.showError('Please upload your resume to continue.');
      return;
    }

    final String? resumePath = resume.path;
    if (resumePath == null || resumePath.isEmpty) {
      SnackbarHelper.showError('Selected resume file path is unavailable.');
      return;
    }

    isLoading.value = true;
    try {
      final Map<String, dynamic> res = await _profileService.addResume(
        resumePath: resumePath,
      );

      SnackbarHelper.showSuccess(
        res['message']?.toString() ?? 'Resume uploaded successfully',
      );
      Get.toNamed(AppRoutes.profile);
    } on ApiException catch (e) {
      SnackbarHelper.showError(e.message);
    } catch (_) {
      SnackbarHelper.showError('Unable to upload resume. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  void addSkill() {
    final String skill = skillController.text.trim();
    if (skill.isEmpty || skills.contains(skill)) {
      skillController.clear();
      return;
    }
    skills.add(skill);
    skillController.clear();
  }

  void removeSkill(String skill) {
    skills.remove(skill);
  }

  Future<void> pickDate(
    BuildContext context,
    TextEditingController targetController, {
    TextEditingController? minDateController,
  }) async {
    final DateTime? minDate = minDateController == null
        ? null
        : _parseDate(minDateController.text);
    final DateTime firstDate = minDate ?? DateTime(1970);
    final DateTime lastDate = DateTime(2040);
    DateTime initialDate = _parseDate(targetController.text) ?? DateTime.now();
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    } else if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) {
      targetController.text = DateFormat('dd/MM/yyyy').format(picked);
      if (_profileSubmitted) {
        profileFormKey.currentState?.validate();
      }
    }
  }

  String? validateStartDate(String? value) {
    if (_parseDate(value ?? '') == null) {
      return 'Select start date';
    }
    return null;
  }

  String? validateEndDate(
    String? value,
    TextEditingController startController,
  ) {
    final DateTime? endDate = _parseDate(value ?? '');
    if (endDate == null) {
      return 'Select end date';
    }
    final DateTime? startDate = _parseDate(startController.text);
    if (startDate != null && endDate.isBefore(startDate)) {
      return 'Must be after start date';
    }
    return null;
  }

  DateTime? _parseDate(String text) {
    if (text.trim().isEmpty) {
      return null;
    }
    return DateFormat('dd/MM/yyyy').tryParseStrict(text.trim());
  }

  void onNextFromProfile() {
    _profileSubmitted = true;
    final bool isValid = profileFormKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    Get.toNamed(AppRoutes.chooseVideo);
  }

  bool _isSupportedResumeFormat(PlatformFile file) {
    final String extension = (file.extension ?? '').toLowerCase();
    final String lowerName = file.name.toLowerCase();
    return extension == 'pdf' ||
        extension == 'doc' ||
        extension == 'docx' ||
        lowerName.endsWith('.pdf') ||
        lowerName.endsWith('.doc') ||
        lowerName.endsWith('.docx');
  }

  bool _isSupportedImageFormat(XFile file) {
    final String lowerName = file.name.toLowerCase();
    final String lowerPath = file.path.toLowerCase();
    return lowerName.endsWith('.png') ||
        lowerName.endsWith('.jpg') ||
        lowerName.endsWith('.jpeg') ||
        lowerPath.endsWith('.png') ||
        lowerPath.endsWith('.jpg') ||
        lowerPath.endsWith('.jpeg');
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    final double kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(0)} KB';
    }
    final double mb = kb / 1024;
    return '${mb.toStringAsFixed(2)} MB';
  }

  @override
  void onClose() {
    fullNameController.dispose();
    skillController.dispose();
    universityController.dispose();
    educationStartDateController.dispose();
    educationEndDateController.dispose();
    companyController.dispose();
    roleController.dispose();
    workStartDateController.dispose();
    workEndDateController.dispose();
    super.onClose();
  }
}
