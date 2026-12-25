import 'package:flutter/material.dart';

import 'component_styles.dart';

/// Read-only, color-coded badge (e.g. Paid, Pending, Failed).
class GlobalBadge extends StatelessWidget {
  const GlobalBadge({
    super.key,
    required this.label,
    this.status = ComponentStatus.neutral,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.borderColor,
    this.size = ComponentSize.small,
    this.borderRadius = 100,
  });

  final String label;
  final ComponentStatus status;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final ComponentSize size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = StatusColors.from(context, status);
    final foreground = foregroundColor ?? colors.foreground;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.horizontalPadding,
        vertical: size.verticalPadding / 2,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.background,
        borderRadius: ComponentStyles.rounded(borderRadius),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Icon(icon, color: iconColor ?? foreground, size: size.iconSize),
            ),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
