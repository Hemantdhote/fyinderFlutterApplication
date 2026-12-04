import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fyinderflutterapplication/core/theme/app_colors.dart';

import '../../../core/global_widgets/custom_button.dart';
import '../../../core/theme/app_text_styles.dart';

class OnboardingContent extends StatelessWidget {
  const OnboardingContent({
    super.key,
    required this.title,
    required this.subtitle,
    required this.illustrationAsset,
    required this.buttonText,
    required this.onGetStarted,
  });

  final String title;
  final String subtitle;
  final String illustrationAsset;
  final String buttonText;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompact = constraints.maxHeight < 340;
        final Widget illustration = SvgPicture.asset(
          illustrationAsset,
          fit: BoxFit.contain,
        );

        final List<Widget> headerWidgets = [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.heading.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.subtitle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
        ];

        if (isCompact) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Column(
              children: [
                ...headerWidgets,
                SizedBox(height: 170, child: illustration),
                const SizedBox(height: 1),
                CustomButton(text: buttonText, onPressed: onGetStarted),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            children: [
              ...headerWidgets,
              Expanded(child: Center(child: illustration)),
              const SizedBox(height: 16),
              CustomButton(text: buttonText, onPressed: onGetStarted),
            ],
          ),
        );
      },
    );
  }
}
