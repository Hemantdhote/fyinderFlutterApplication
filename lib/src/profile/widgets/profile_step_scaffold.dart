import 'package:flutter/material.dart';

import '../../../core/global_widgets/app_background_scaffold.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/widgets/auth_header.dart';
import 'step_progress_indicator.dart';

class ProfileStepScaffold extends StatelessWidget {
  const ProfileStepScaffold({
    super.key,
    required this.currentStep,
    required this.child,
    this.headerTitle = 'Profile',
    this.totalSteps = 4,
    this.stepProgress,
    this.whiteSheetTop = 140,
    this.onBackTap,
  });

  final String headerTitle;
  final int currentStep;
  final int totalSteps;
  final double? stepProgress;
  final double whiteSheetTop;
  final VoidCallback? onBackTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const double badgeContainerSize = 96;
    final double badgeTop = whiteSheetTop - (badgeContainerSize / 2);

    return AppBackgroundScaffold(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AuthHeader(
              title: headerTitle,
              onBackPressed: onBackTap,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            top: whiteSheetTop,
                            child: Container(
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(28),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: badgeTop,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                width: badgeContainerSize,
                                height: badgeContainerSize,
                                decoration: const BoxDecoration(
                                  color: AppColors.surface,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: StepProgressIndicator(
                                  currentStep: currentStep,
                                  totalSteps: totalSteps,
                                  progress: stepProgress,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              24,
                              whiteSheetTop + 62,
                              24,
                              28,
                            ),
                            child: child,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
