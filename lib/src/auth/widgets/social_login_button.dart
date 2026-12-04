import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class SocialLoginButton extends StatelessWidget {
  const SocialLoginButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: icon,
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
      style: OutlinedButton.styleFrom(
        fixedSize: const Size.fromHeight(46),
        backgroundColor: AppColors.socialBtnBg,
        side: const BorderSide(color: AppColors.border, width: 0.8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class SocialLoginSection extends StatelessWidget {
  const SocialLoginSection({
    super.key,
    required this.onGooglePressed,
    required this.onApplePressed,
  });

  final VoidCallback onGooglePressed;
  final VoidCallback onApplePressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.divider)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'or continue with',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const Expanded(child: Divider(color: AppColors.divider)),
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
                onPressed: onGooglePressed,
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
                onPressed: onApplePressed,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
