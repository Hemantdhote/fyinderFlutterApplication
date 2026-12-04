import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/global_widgets/app_background_scaffold.dart';
import '../../../core/theme/app_colors.dart';
import 'auth_header.dart';

class AuthScreenScaffold extends StatelessWidget {
  const AuthScreenScaffold({
    super.key,
    required this.title,
    required this.imagePath,
    required this.child,
    this.imageHeight = 375,
    this.whiteBoxTop = 258,
    this.topSpace = 0,
    this.onBackTap,
  });

  final String title;
  final String imagePath;
  final Widget child;
  final double imageHeight;
  final double whiteBoxTop;
  final double topSpace;
  final VoidCallback? onBackTap;

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return AppBackgroundScaffold(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AuthHeader(
              title: title,
              onBackPressed: onBackTap,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  constraints: BoxConstraints(minHeight: screenHeight - 90),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        top: whiteBoxTop + topSpace,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(24, 4 + topSpace, 24, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: SvgPicture.asset(
                                imagePath,
                                height: imageHeight,
                              ),
                            ),
                            const SizedBox(height: 12),
                            child,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
