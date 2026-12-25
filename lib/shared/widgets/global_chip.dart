import 'package:flutter/material.dart';

import 'component_styles.dart';

class GlobalChip extends StatelessWidget {
  const GlobalChip({
    super.key,
    required this.label,
    this.icon,
    this.status = ComponentStatus.neutral,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.selectedBackgroundColor,
    this.borderColor,
    this.size = ComponentSize.small,
    this.borderRadius = ComponentStyles.radius,
    this.selected = false,
    this.enabled = true,
    this.onPressed,
    this.onSelected,
    this.onDeleted,
  }) : assert(onPressed == null || onSelected == null);

  final String label;
  final IconData? icon;
  final ComponentStatus status;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final Color? selectedBackgroundColor;
  final Color? borderColor;
  final ComponentSize size;
  final double borderRadius;
  final bool selected;
  final bool enabled;
  final VoidCallback? onPressed;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final colors = StatusColors.from(context, status);
    final foreground = enabled
        ? foregroundColor ?? colors.foreground
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38);
    final background = enabled
        ? backgroundColor ?? colors.background
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08);
    final shape = RoundedRectangleBorder(
      borderRadius: ComponentStyles.rounded(borderRadius),
    );
    final side = borderColor == null
        ? BorderSide.none
        : BorderSide(color: borderColor!);
    final avatar = icon == null
        ? null
        : Icon(icon, color: enabled ? iconColor ?? foreground : foreground, size: size.iconSize);

    // Use an ordinary Chip for a purely informational label.
    if (onPressed == null && onSelected == null && onDeleted == null) {
      return Chip(
        label: Text(label),
        avatar: avatar,
        backgroundColor: background,
        labelStyle: TextStyle(color: foreground),
        padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding / 2),
        shape: shape,
        side: side,
      );
    }

    return InputChip(
      label: Text(label),
      avatar: avatar,
      backgroundColor: background,
      selectedColor: selectedBackgroundColor ?? background,
      disabledColor: background,
      labelStyle: TextStyle(color: foreground),
      checkmarkColor: foreground,
      deleteIconColor: iconColor ?? foreground,
      padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding / 2),
      shape: shape,
      side: side,
      selected: selected,
      isEnabled: enabled,
      onPressed: enabled ? onPressed : null,
      onSelected: enabled ? onSelected : null,
      onDeleted: enabled ? onDeleted : null,
    );
  }
}
