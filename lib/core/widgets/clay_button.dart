import 'package:flutter/material.dart' hide BoxDecoration, BoxShadow;
import 'package:flutter_inset_shadow/flutter_inset_shadow.dart';

import '../constants/app_colors.dart';

class ClayButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool isFullWidth;
  final double height;

  const ClayButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor = AppColors.terracotta,
    this.foregroundColor = AppColors.white,
    this.isFullWidth = false,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null;

    final decoration = BoxDecoration(
      color: isDisabled
          ? backgroundColor.withValues(alpha: 0.5)
          : backgroundColor,
      borderRadius: BorderRadius.circular(20),
      boxShadow: isDisabled
          ? []
          : [
              const BoxShadow(
                color: AppColors.clayShadow,
                offset: Offset(5, 6),
                blurRadius: 12,
              ),
              const BoxShadow(
                color: Color(0x66FFFFFF),
                offset: Offset(-3, -3),
                blurRadius: 7,
                inset: true,
              ),
              const BoxShadow(
                color: Color(0x335C4938),
                offset: Offset(3, 3),
                blurRadius: 7,
                inset: true,
              ),
            ],
    );

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: decoration,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisSize: isFullWidth
                      ? MainAxisSize.max
                      : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: foregroundColor, size: 19),
                      const SizedBox(width: 9),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        color: foregroundColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
