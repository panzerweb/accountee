import 'package:flutter/material.dart';

import 'base_button.dart';
import 'component_styles.dart';

abstract final class GlobalAlertDialog {
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    String buttonText = 'Okay',
    bool barrierDismissible = true,
    IconData? icon,
    ComponentStatus status = ComponentStatus.neutral,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? iconColor,
    Color? buttonBackgroundColor,
    Color? buttonForegroundColor,
    double borderRadius = ComponentStyles.radius,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) {
        final colors = StatusColors.from(dialogContext, status);
        final foreground = foregroundColor ??
            Theme.of(dialogContext).colorScheme.onSurface;
        return AlertDialog(
          scrollable: true,
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: ComponentStyles.rounded(borderRadius),
          ),
          icon: icon != null || status != ComponentStatus.neutral
              ? Icon(icon ?? colors.icon, color: iconColor ?? colors.foreground)
              : null,
          title: Text(title, style: TextStyle(color: foreground)),
          content: Text(message, style: TextStyle(color: foreground)),
          actions: [
            BaseButton(
              text: buttonText,
              backgroundColor: buttonBackgroundColor,
              foregroundColor: buttonForegroundColor,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        );
      },
    );
  }
}
