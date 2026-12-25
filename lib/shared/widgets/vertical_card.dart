import 'package:flutter/material.dart';

import 'card_parts.dart';
import 'component_styles.dart';

/// Column layout, ideal for grids, dashboard metrics and product cards.
class VerticalCard extends StatelessWidget {
  const VerticalCard({
    super.key,
    this.title,
    this.subtitle,
    this.child,
    this.footer,
    this.image,
    this.icon,
    this.media,
    this.onTap,
    this.backgroundColor,
    this.foregroundColor,
    this.subtitleColor,
    this.iconColor,
    this.mediaBackgroundColor,
    this.borderColor,
    this.size = ComponentSize.medium,
    this.width,
    this.height,
    this.fullWidth = true,
    this.borderRadius = ComponentStyles.radius,
    this.mediaHeight = 144,
    this.imageFit = BoxFit.cover,
    this.elevation = 0,
  }) : assert(
          (image == null ? 0 : 1) +
              (icon == null ? 0 : 1) +
              (media == null ? 0 : 1) <= 1,
          'Provide only one of image, icon or media.',
        );

  final String? title;
  final String? subtitle;
  final Widget? child;
  final Widget? footer;
  final ImageProvider<Object>? image;
  final IconData? icon;
  final Widget? media;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? subtitleColor;
  final Color? iconColor;
  final Color? mediaBackgroundColor;
  final Color? borderColor;
  final ComponentSize size;
  final double? width;
  final double? height;
  final bool fullWidth;
  final double borderRadius;
  final double mediaHeight;
  final BoxFit imageFit;
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final hasMedia = image != null || icon != null || media != null;
    final hasText = title != null || subtitle != null || child != null;
    return CardShell(
      borderRadius: borderRadius,
      fullWidth: fullWidth,
      elevation: elevation,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      width: width,
      height: height ?? size.minHeight,
      onTap: onTap,
      child: Padding(
        padding: size.padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasMedia)
              CardMedia(
                image: image,
                icon: icon,
                media: media,
                height: mediaHeight,
                width: double.infinity,
                borderRadius: borderRadius / 1.3,
                iconColor: iconColor ?? foregroundColor,
                backgroundColor: mediaBackgroundColor,
                fit: imageFit,
              ),
            if (hasMedia && hasText) const SizedBox(height: 12),
            if (hasText)
              CardTextContent(
                title: title,
                subtitle: subtitle,
                child: child,
                foregroundColor: foregroundColor,
                subtitleColor: subtitleColor,
              ),
            if (footer != null) ...[
              if (hasMedia || hasText) const SizedBox(height: 12),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}
