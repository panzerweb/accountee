import 'package:flutter/material.dart';

import 'component_styles.dart';

class CustomIconButton extends StatelessWidget {
  const CustomIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.size = ComponentSize.medium,
    this.iconSize,
    this.width,
    this.height,
    this.fullWidth = false,
    this.borderRadius = ComponentStyles.radius,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final ComponentSize size;
  final double? iconSize;
  final double? width;
  final double? height;
  final bool fullWidth;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: iconSize ?? size.iconSize,
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor ?? scheme.surfaceContainerHighest,
        foregroundColor: iconColor ?? foregroundColor ?? scheme.onSurfaceVariant,
        disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.08),
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        minimumSize: Size(size.minHeight, height ?? size.minHeight),
        padding: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: ComponentStyles.rounded(borderRadius),
        ),
      ),
    );
    return ComponentStyles.widthConstrained(
      width: width,
      fullWidth: fullWidth,
      child: button,
    );
  }
}
