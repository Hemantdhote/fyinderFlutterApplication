import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';

class SnackbarHelper {
  static void showSuccess(String message, {String title = 'Success'}) {
    _show(title, message, AppColors.success);
  }

  static void showError(String message, {String title = 'Error'}) {
    _show(title, message, AppColors.error);
  }

  static void _show(String title, String message, Color bgColor) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: bgColor,
      colorText: AppColors.textLight,
      margin: const EdgeInsets.all(12),
    );
  }
}
