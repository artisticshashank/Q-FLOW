import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:q_flow/theme/app_theme.dart';

class GlassmorphicContainer extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final Widget child;
  final GestureTapCallback? onTap;
  final EdgeInsetsGeometry? padding;

  const GlassmorphicContainer({
    super.key,
    this.width,
    this.height,
    required this.borderRadius,
    required this.child,
    this.onTap,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: width,
            height: height,
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              color: AppColors.glassmorphicBackground,
              border: Border.all(color: AppColors.glassmorphicBorder, width: 1),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
