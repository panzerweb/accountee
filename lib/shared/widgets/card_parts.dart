import 'package:flutter/material.dart';

import 'component_styles.dart';

/// Internal building blocks shared by the horizontal and vertical cards.
class CardMedia extends StatelessWidget {
  const CardMedia({
    super.key,
    this.image,
    this.icon,
    this.media,
    required this.height,
    this.width,
    required this.borderRadius,
    this.iconColor,
    this.backgroundColor,
    this.iconSize = 30,
    this.fit = BoxFit.cover,
  });

  final ImageProvider<Object>? image;
  final IconData? icon;
  final Widget? media;
  final double height;
  final double? width;
  final double borderRadius;
  final Color? iconColor;
  final Color? backgroundColor;
  final double iconSize;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = iconColor ?? scheme.onSurfaceVariant;
    final Widget content;

    if (media != null) {
      content = media!;
    } else if (image != null) {
      content = Image(
        image: image!,
        fit: fit,
        errorBuilder: (_, _, _) =>
            Center(child: Icon(Icons.broken_image_outlined, color: foreground)),
      );
    } else {
      content = Center(
        child: Icon(icon, size: iconSize, color: foreground),
      );
    }

    return ClipRRect(
      borderRadius: ComponentStyles.rounded(borderRadius),
      child: ColoredBox(
        color: backgroundColor ?? scheme.surfaceContainerHighest,
        child: SizedBox(width: width, height: height, child: content),
      ),
    );
  }
}

class CardShell extends StatelessWidget {
  const CardShell({
    super.key,
    required this.child,
    required this.borderRadius,
    required this.fullWidth,
    required this.elevation,
    this.backgroundColor,
    this.borderColor,
    this.width,
    this.height,
    this.onTap,
  });

  final Widget child;
  final double borderRadius;
  final bool fullWidth;
  final double elevation;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? width;
  final double? height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: ComponentStyles.rounded(borderRadius),
      side: BorderSide(color: borderColor ?? scheme.outlineVariant),
    );

    return ComponentStyles.widthConstrained(
      width: width,
      fullWidth: fullWidth,
      child: Material(
        color: backgroundColor ?? scheme.surfaceContainerLow,
        shape: shape,
        elevation: elevation,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height ?? 0),
            child: child,
          ),
        ),
      ),
    );
  }
}

class CardTextContent extends StatelessWidget {
  const CardTextContent({
    super.key,
    this.title,
    this.subtitle,
    this.child,
    this.foregroundColor,
    this.subtitleColor,
  });

  final String? title;
  final String? subtitle;
  final Widget? child;
  final Color? foregroundColor;
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = foregroundColor ?? theme.colorScheme.onSurface;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Text(
            title!,
            style: theme.textTheme.titleMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        if (subtitle != null) ...[
          if (title != null) const SizedBox(height: 4),
          Text(
            subtitle!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color:
                  subtitleColor ??
                  foregroundColor ??
                  theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (child != null) ...[
          if (title != null || subtitle != null) const SizedBox(height: 8),
          DefaultTextStyle.merge(
            style: TextStyle(color: foreground),
            child: child!,
          ),
        ],
      ],
    );
  }
}
