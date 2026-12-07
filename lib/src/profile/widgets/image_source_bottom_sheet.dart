import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/global_widgets/custom_button.dart';
import '../../../core/theme/app_colors.dart';

class ImageSourceBottomSheet extends StatelessWidget {
  const ImageSourceBottomSheet({
    super.key,
    required this.onSourceSelected,
  });

  final ValueChanged<ImageSource> onSourceSelected;

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<ImageSource> onSourceSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ImageSourceBottomSheet(
        onSourceSelected: onSourceSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        decoration: BoxDecoration(
          color: const Color(0xFF2B2B2B),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Choose option',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textLight,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _SourceOptionButton(
                  icon: Icons.image_outlined,
                  label: 'Gallery',
                  onTap: () {
                    Navigator.of(context).pop();
                    onSourceSelected(ImageSource.gallery);
                  },
                ),
                _SourceOptionButton(
                  icon: Icons.camera,
                  label: 'Camera',
                  onTap: () {
                    Navigator.of(context).pop();
                    onSourceSelected(ImageSource.camera);
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Cancel',
              height: 48,
              backgroundColor: const Color(0xFF8C8C8C),
              foregroundColor: AppColors.textLight,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceOptionButton extends StatelessWidget {
  const _SourceOptionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 26,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}
