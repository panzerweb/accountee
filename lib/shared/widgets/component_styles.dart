import 'package:flutter/material.dart';

/// Shared visual defaults. Override these per component or change them here.
abstract final class ComponentStyles {
  static const double radius = 14;
  static const double gap = 8;

  static BorderRadius rounded([double radius = ComponentStyles.radius]) =>
      BorderRadius.circular(radius);

  /// Full width needs a bounded parent. In a Row, wrap the widget in Expanded.
  static Widget widthConstrained({
    required Widget child,
    bool fullWidth = false,
    double? width,
  }) {
    if (!fullWidth && width == null) return child;
    return SizedBox(
      width: width ?? (fullWidth ? double.infinity : null),
      child: child,
    );
  }
}

enum ComponentSize {
  small,
  medium,
  large;

  double get minHeight => switch (this) {
        small => 40,
        medium => 48,
        large => 56,
      };

  double get iconSize => switch (this) {
        small => 18,
        medium => 20,
        large => 24,
      };

  double get horizontalPadding => switch (this) {
        small => 12,
        medium => 16,
        large => 20,
      };

  double get verticalPadding => switch (this) {
        small => 8,
        medium => 12,
        large => 16,
      };

  EdgeInsets get padding => EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      );
}

enum ComponentStatus { neutral, info, success, warning, error }

class StatusColors {
  final Color background;
  final Color foreground;
  final IconData icon;

  const StatusColors(this.background, this.foreground, this.icon);

  factory StatusColors.from(BuildContext context, ComponentStatus status) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;

    return switch (status) {
      ComponentStatus.neutral => StatusColors(
          scheme.surfaceContainerHighest,
          scheme.onSurfaceVariant,
          Icons.info_outline,
        ),
      ComponentStatus.info => StatusColors(
          dark ? const Color(0xFF183B64) : const Color(0xFFE1F0FF),
          dark ? const Color(0xFFB8D9FF) : const Color(0xFF184D85),
          Icons.info_outline,
        ),
      ComponentStatus.success => StatusColors(
          dark ? const Color(0xFF173D2B) : const Color(0xFFE2F6E9),
          dark ? const Color(0xFFADE7C1) : const Color(0xFF175B36),
          Icons.check_circle_outline,
        ),
      ComponentStatus.warning => StatusColors(
          dark ? const Color(0xFF493613) : const Color(0xFFFFF1CE),
          dark ? const Color(0xFFFFDE94) : const Color(0xFF715000),
          Icons.warning_amber_rounded,
        ),
      ComponentStatus.error => StatusColors(
          scheme.errorContainer,
          scheme.onErrorContainer,
          Icons.error_outline,
        ),
    };
  }
}
