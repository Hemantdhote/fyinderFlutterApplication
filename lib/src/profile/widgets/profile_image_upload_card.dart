import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import 'dashed_border_painter.dart';

class ProfileImageUploadCard extends StatelessWidget {
  const ProfileImageUploadCard({
    super.key,
    required this.selectedImage,
    required this.imageSizeText,
    required this.onTapUpload,
    required this.onTapRemove,
  });

  final XFile? selectedImage;
  final String imageSizeText;
  final VoidCallback onTapUpload;
  final VoidCallback onTapRemove;

  @override
  Widget build(BuildContext context) {
    if (selectedImage == null) {
      return _EmptyUploadBox(onTap: onTapUpload);
    }

    return _SelectedImageCard(
      imageFile: selectedImage!,
      imageSizeText: imageSizeText,
      onChangeTap: onTapUpload,
      onRemoveTap: onTapRemove,
    );
  }
}

class _EmptyUploadBox extends StatelessWidget {
  const _EmptyUploadBox({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: DashedBorderPainter(
          color: AppColors.accent.withValues(alpha: 0.45),
          borderRadius: 10,
        ),
        child: Container(
          width: double.infinity,
          height: 210,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFCF5),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                size: 54,
                color: AppColors.textSecondary,
              ),
              SizedBox(height: 14),
              Text(
                'Upload Profile picture',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Only .png, .jpg formats are supported.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textColor,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedImageCard extends StatelessWidget {
  const _SelectedImageCard({
    required this.imageFile,
    required this.imageSizeText,
    required this.onChangeTap,
    required this.onRemoveTap,
  });

  final XFile imageFile;
  final String imageSizeText;
  final VoidCallback onChangeTap;
  final VoidCallback onRemoveTap;

  String _displayFileName(XFile file) {
    final String rawName = file.name.isNotEmpty ? file.name : file.path;
    return rawName.split(RegExp(r'[/\\]')).last;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              width: 56,
              height: 56,
              child: kIsWeb
                  ? Image.network(imageFile.path, fit: BoxFit.cover)
                  : Image.file(File(imageFile.path), fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _displayFileName(imageFile),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  imageSizeText,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onChangeTap,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Text(
                'Change',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onRemoveTap,
            borderRadius: BorderRadius.circular(16),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(
                Icons.close,
                size: 18,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
