import 'package:flutter/material.dart';

import 'component_styles.dart';

enum SnackBarStatus {
  info(ComponentStatus.info),
  success(ComponentStatus.success),
  warning(ComponentStatus.warning),
  error(ComponentStatus.error);

  const SnackBarStatus(this.semanticStatus);
  final ComponentStatus semanticStatus;
}

abstract final class GlobalSnackBar {
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context, {
    required String message,
    SnackBarStatus status = SnackBarStatus.info,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? iconColor,
    IconData? icon,
    bool showIcon = true,
    bool showCloseIcon = true,
    double borderRadius = ComponentStyles.radius,
    double? width,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
    bool replaceCurrent = true,
  }) {
    assert((actionLabel == null) == (onAction == null));
    final colors = StatusColors.from(context, status.semanticStatus);
    final foreground = foregroundColor ?? colors.foreground;
    final messenger = ScaffoldMessenger.of(context);

    if (replaceCurrent) messenger.clearSnackBars();

    return messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (showIcon) ...[
              Icon(icon ?? colors.icon, color: iconColor ?? foreground),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(message, style: TextStyle(color: foreground))),
          ],
        ),
        backgroundColor: backgroundColor ?? colors.background,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: ComponentStyles.rounded(borderRadius),
        ),
        width: width,
        margin: width == null ? const EdgeInsets.all(16) : null,
        duration: duration,
        showCloseIcon: showCloseIcon,
        closeIconColor: foreground,
        action: actionLabel != null && onAction != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: foreground,
                onPressed: onAction,
              )
            : null,
      ),
    );
  }

  static void hide(BuildContext context) =>
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
}
