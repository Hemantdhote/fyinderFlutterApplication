import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'dashed_border_painter.dart';

class ResumeUploadCard extends StatelessWidget {
  const ResumeUploadCard({
    super.key,
    required this.selectedResume,
    required this.fileSizeText,
    required this.onTapUpload,
    required this.onTapRemove,
  });

  final PlatformFile? selectedResume;
  final String fileSizeText;
  final VoidCallback onTapUpload;
  final VoidCallback onTapRemove;

  @override
  Widget build(BuildContext context) {
    if (selectedResume == null) {
      return _EmptyResumeBox(onTap: onTapUpload);
    }

    return _SelectedResumeCard(
      resumeFile: selectedResume!,
      fileSizeText: fileSizeText,
      onChangeTap: onTapUpload,
      onRemoveTap: onTapRemove,
    );
  }
}

class _EmptyResumeBox extends StatelessWidget {
  const _EmptyResumeBox({required this.onTap});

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
          height: 220,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFCF5),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ResumeUploadIcon(),
              SizedBox(height: 14),
              Text(
                'Upload file',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Only .pdf, .doc, .docx formats\nare supported.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textColor,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'File must be under 5MB.',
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

class _ResumeUploadIcon extends StatelessWidget {
  const _ResumeUploadIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 58,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(
            Icons.description_outlined,
            size: 52,
            color: AppColors.textSecondary,
          ),
          Positioned(
            left: 4,
            top: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFCF5),
                border: Border.all(
                  color: AppColors.textSecondary,
                  width: 1.4,
                ),
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Text(
                'PDF',
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  height: 1.1,
                ),
              ),
            ),
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFFFFCF5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_circle_up_outlined,
                size: 22,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedResumeCard extends StatelessWidget {
  const _SelectedResumeCard({
    required this.resumeFile,
    required this.fileSizeText,
    required this.onChangeTap,
    required this.onRemoveTap,
  });

  final PlatformFile resumeFile;
  final String fileSizeText;
  final VoidCallback onChangeTap;
  final VoidCallback onRemoveTap;

  IconData _fileIcon(PlatformFile file) {
    final String ext = (file.extension ?? '').toLowerCase();
    if (ext == 'pdf' || file.name.toLowerCase().endsWith('.pdf')) {
      return Icons.picture_as_pdf_outlined;
    }
    return Icons.description_outlined;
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
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E8),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              _fileIcon(resumeFile),
              size: 28,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  resumeFile.name,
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
                  fileSizeText,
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
