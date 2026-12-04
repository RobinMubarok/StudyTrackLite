import 'package:flutter/material.dart' hide BoxDecoration, BoxShadow;
import 'package:flutter_inset_shadow/flutter_inset_shadow.dart';

import '../constants/app_colors.dart';

class ClayCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final bool showInnerShadow;

  const ClayCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(18),
    this.radius = 24,
    this.onTap,
    this.showInnerShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final shadows = <BoxShadow>[
      const BoxShadow(
        color: AppColors.clayShadow,
        offset: Offset(6, 8),
        blurRadius: 16,
      ),
    ];

    if (showInnerShadow) {
      shadows.addAll([
        const BoxShadow(
          color: Color(0xCCFFFFFF),
          offset: Offset(-4, -4),
          blurRadius: 8,
          inset: true,
        ),
        const BoxShadow(
          color: AppColors.clayDarkShadow,
          offset: Offset(4, 4),
          blurRadius: 8,
          inset: true,
        ),
      ]);
    }

    return Container(
      decoration: BoxDecoration(
        color: color ?? AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadows,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
