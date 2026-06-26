import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final Color? borderColor;
  final Color? backgroundColor;
  final List<BoxShadow>? shadows;
  final VoidCallback? onTap;
  final double blurStrength;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.borderColor,
    this.backgroundColor,
    this.shadows,
    this.onTap,
    this.blurStrength = 10,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius ?? AppConstants.radiusXL),
          boxShadow: shadows ?? [
            BoxShadow(color: AppColors.shadowDeep, blurRadius: 16, offset: const Offset(0, 4)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius ?? AppConstants.radiusXL),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blurStrength, sigmaY: blurStrength),
            child: Container(
              padding: padding ?? const EdgeInsets.all(AppConstants.spacingL),
              decoration: BoxDecoration(
                color: backgroundColor ?? AppColors.bgGlass,
                borderRadius: BorderRadius.circular(borderRadius ?? AppConstants.radiusXL),
                border: Border.all(
                  color: borderColor ?? AppColors.glassBorder,
                  width: 1,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class DangerGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const DangerGlassCard({super.key, required this.child, this.padding, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: child,
      padding: padding,
      onTap: onTap,
      borderColor: AppColors.glassBorderAccent,
      backgroundColor: AppColors.accentGlow.withOpacity(0.08),
      shadows: [BoxShadow(color: AppColors.shadowRed, blurRadius: 20, offset: const Offset(0, 4))],
    );
  }
}
