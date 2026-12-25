import 'package:flutter/material.dart';

import 'component_styles.dart';

class GlobalListTile extends StatelessWidget {
  const GlobalListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.subtitleColor,
    this.borderColor,
    this.selectedBackgroundColor,
    this.size = ComponentSize.medium,
    this.width,
    this.height,
    this.fullWidth = true,
    this.borderRadius = ComponentStyles.radius,
    this.enabled = true,
    this.selected = false,
  }) : assert(icon == null || leading == null);

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final Color? subtitleColor;
  final Color? borderColor;
  final Color? selectedBackgroundColor;
  final ComponentSize size;
  final double? width;
  final double? height;
  final bool fullWidth;
  final double borderRadius;
  final bool enabled;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = enabled
        ? foregroundColor ?? (selected ? scheme.onSecondaryContainer : scheme.onSurface)
        : scheme.onSurface.withValues(alpha: 0.38);
    final resolvedIcon = enabled ? iconColor ?? foreground : foreground;
    final shape = RoundedRectangleBorder(
      borderRadius: ComponentStyles.rounded(borderRadius),
      side: borderColor == null
          ? BorderSide.none
          : BorderSide(color: borderColor!),
    );

    return ComponentStyles.widthConstrained(
      width: width,
      fullWidth: fullWidth,
      child: Material(
        color: selected
            ? selectedBackgroundColor ?? scheme.secondaryContainer
            : backgroundColor ?? scheme.surfaceContainerLow,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          enabled: enabled,
          selected: selected,
          shape: shape,
          contentPadding: EdgeInsets.symmetric(horizontal: size.horizontalPadding),
          minTileHeight: height ?? size.minHeight,
          textColor: foreground,
          selectedColor: foreground,
          iconColor: resolvedIcon,
          leading: leading ??
              (icon == null ? null : Icon(icon, size: size.iconSize)),
          title: Text(title),
          subtitle: subtitle == null
              ? null
              : Text(
                  subtitle!,
                  style: TextStyle(
                    color: enabled
                        ? subtitleColor ?? foregroundColor ?? foreground
                        : foreground,
                  ),
                ),
          trailing: trailing,
          onTap: enabled ? onTap : null,
          onLongPress: enabled ? onLongPress : null,
        ),
      ),
    );
  }
}
