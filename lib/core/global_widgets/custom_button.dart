import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// A reusable primary/outlined button used across the application.
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.isOutlined = false,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.width = double.infinity,
    this.height = 58,
    this.borderRadius = 8,
    this.padding,
    this.icon,
    this.textStyle,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final bool isOutlined;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Widget? icon;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final bool effectiveDisabled = isDisabled || isLoading || onPressed == null;
    final Color resolvedBg = isOutlined
        ? (backgroundColor ?? Colors.transparent)
        : (backgroundColor ?? AppColors.primary);
    final Color resolvedFg =
        foregroundColor ??
        (isOutlined ? AppColors.primary : AppColors.textLight);
    final Color resolvedBorder = borderColor ?? AppColors.primary;

    final BorderSide side = isOutlined
        ? BorderSide(
            color: effectiveDisabled
                ? resolvedBorder.withValues(alpha: 0.4)
                : resolvedBorder,
            width: 1.2,
          )
        : BorderSide.none;

    final ButtonStyle style = ElevatedButton.styleFrom(
      backgroundColor: resolvedBg,
      foregroundColor: resolvedFg,
      disabledBackgroundColor: isOutlined
          ? resolvedBg
          : resolvedBg.withValues(alpha: 0.55),
      disabledForegroundColor: resolvedFg.withValues(alpha: 0.7),
      elevation: 0,
      shadowColor: Colors.transparent,
      minimumSize: Size(width ?? 0, height),
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: side,
      ),
    );

    final Widget child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(resolvedFg),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[icon!, const SizedBox(width: 8)],
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      textStyle ??
                      AppTextStyles.button.copyWith(color: resolvedFg),
                ),
              ),
            ],
          );

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: effectiveDisabled ? null : onPressed,
        style: style,
        child: child,
      ),
    );
  }
}
