import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

class AppBackgroundScaffold extends StatelessWidget {
  const AppBackgroundScaffold({
    super.key,
    required this.child,
    this.isDarkNavigationBar = false,
  });

  final Widget child;

  final bool isDarkNavigationBar;

  @override
  Widget build(BuildContext context) {
    final SystemUiOverlayStyle overlayStyle =
        SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor:
          isDarkNavigationBar ? AppColors.primary : AppColors.surface,
      systemNavigationBarIconBrightness:
          isDarkNavigationBar ? Brightness.light : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            SvgPicture.asset(
              'assets/images/splash.svg',
              fit: BoxFit.cover,
            ),
            child,
          ],
        ),
      ),
    );
  }
}
