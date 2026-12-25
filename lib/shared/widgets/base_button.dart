import 'package:flutter/material.dart';

import 'component_styles.dart';

class BaseButton extends StatelessWidget {
  const BaseButton({
    super.key,
    this.text,
    this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.size = ComponentSize.medium,
    this.width,
    this.height,
    this.fullWidth = false,
    this.borderRadius = ComponentStyles.radius,
    this.tooltip,
  }) : assert(text != null || icon != null, 'Provide text or an icon.');

  final String? text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final ComponentSize size;
  final double? width;
  /// Minimum height, so larger accessibility text can still fit.
  final double? height;
  final bool fullWidth;
  final double borderRadius;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        minimumSize: Size(0, height ?? size.minHeight),
        padding: size.padding,
        shape: RoundedRectangleBorder(
          borderRadius: ComponentStyles.rounded(borderRadius),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null)
            Icon(
              icon,
              size: size.iconSize,
              color: onPressed != null ? iconColor : null,
            ),
          if (text != null && icon != null)
            const SizedBox(width: ComponentStyles.gap),
          if (text != null)
            Flexible(child: Text(text!, textAlign: TextAlign.center)),
        ],
      ),
    );
    return ComponentStyles.widthConstrained(
      width: width,
      fullWidth: fullWidth,
      child: tooltip == null ? button : Tooltip(message: tooltip!, child: button),
    );
  }
}
