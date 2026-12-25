import 'package:flutter/material.dart';

import 'component_styles.dart';

class OutlineButton extends StatelessWidget {
  const OutlineButton({
    super.key,
    this.text,
    this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.borderColor,
    this.borderWidth = 1,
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
  final Color? borderColor;
  final double borderWidth;
  final ComponentSize size;
  final double? width;
  final double? height;
  final bool fullWidth;
  final double borderRadius;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        minimumSize: Size(0, height ?? size.minHeight),
        padding: size.padding,
        shape: RoundedRectangleBorder(
          borderRadius: ComponentStyles.rounded(borderRadius),
        ),
      ).copyWith(
        side: WidgetStateProperty.resolveWith((states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? scheme.onSurface.withValues(alpha: 0.12)
                  : borderColor ?? foregroundColor ?? scheme.outline,
              width: borderWidth,
            )),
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
