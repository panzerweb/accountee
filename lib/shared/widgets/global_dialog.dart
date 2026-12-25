import 'package:flutter/material.dart';

import 'component_styles.dart';

/// Optional general-purpose shell for forms, pickers and custom content.
/// The builder uses the dialog's context for Navigator.pop(context, result).
abstract final class GlobalDialog {
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? iconColor,
    double borderRadius = ComponentStyles.radius,
    double maxWidth = 480,
    EdgeInsetsGeometry padding = const EdgeInsets.all(24),
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) {
        final foreground = foregroundColor ??
            Theme.of(dialogContext).colorScheme.onSurface;
        return Dialog(
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: ComponentStyles.rounded(borderRadius),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: padding,
              child: DefaultTextStyle.merge(
                style: TextStyle(color: foreground),
                child: IconTheme.merge(
                  data: IconThemeData(color: iconColor ?? foreground),
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
