import 'package:flutter/material.dart';

import 'base_button.dart';
import 'component_styles.dart';

abstract final class GlobalConfirmDialog {
  /// Returns false for cancellation, back navigation or barrier dismissal.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    bool destructive = false,
    bool barrierDismissible = false,
    IconData? icon,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? iconColor,
    Color? confirmBackgroundColor,
    Color? confirmForegroundColor,
    double borderRadius = ComponentStyles.radius,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        final foreground = foregroundColor ?? scheme.onSurface;
        return AlertDialog(
          scrollable: true,
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: ComponentStyles.rounded(borderRadius),
          ),
          icon: icon != null
              ? Icon(icon, color: iconColor ?? (destructive ? scheme.error : foreground))
              : null,
          title: Text(title, style: TextStyle(color: foreground)),
          content: Text(message, style: TextStyle(color: foreground)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: TextButton.styleFrom(foregroundColor: foreground),
              child: Text(cancelText),
            ),
            BaseButton(
              text: confirmText,
              backgroundColor: confirmBackgroundColor ??
                  (destructive ? scheme.error : null),
              foregroundColor: confirmForegroundColor ??
                  (destructive ? scheme.onError : null),
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }
}
