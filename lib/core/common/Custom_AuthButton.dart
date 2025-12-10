import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/theme/app_theme.dart';

class CustomAuthButton extends ConsumerWidget {
  final Size withsize;
  final String text;
  final VoidCallback onTap;
  final bool isLoading;
  final Color backgroundColor;

  const CustomAuthButton({
    required this.withsize,
    super.key,
    required this.text,
    required this.onTap,
    this.isLoading = false,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: isLoading
          ? const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.background),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: withsize.width == double.infinity
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              children: [
                Text(
                  text,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward,
                  color: AppColors.foreground,
                  size: 20,
                ),
              ],
            ),
    );
  }
}
