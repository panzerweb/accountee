import 'package:flutter/material.dart';

import 'component_styles.dart';

enum BannerStatus {
  info(ComponentStatus.info),
  success(ComponentStatus.success),
  warning(ComponentStatus.warning),
  error(ComponentStatus.error);

  const BannerStatus(this.semanticStatus);
  final ComponentStatus semanticStatus;
}

abstract final class GlobalMaterialBanner {
  static ScaffoldFeatureController<MaterialBanner, MaterialBannerClosedReason> show(
    BuildContext context, {
    required String message,
    BannerStatus status = BannerStatus.info,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? iconColor,
    IconData? icon,
    bool showIcon = true,
    String dismissLabel = 'Dismiss',
    String? actionLabel,
    VoidCallback? onAction,
    bool replaceCurrent = true,
    bool forceActionsBelow = false,
    double borderRadius = ComponentStyles.radius,
  }) {
    assert((actionLabel == null) == (onAction == null));
    final colors = StatusColors.from(context, status.semanticStatus);
    final foreground = foregroundColor ?? colors.foreground;
    final messenger = ScaffoldMessenger.of(context);
    final actionStyle = TextButton.styleFrom(
      foregroundColor: foreground,
      shape: RoundedRectangleBorder(
        borderRadius: ComponentStyles.rounded(borderRadius),
      ),
    );

    if (replaceCurrent) messenger.clearMaterialBanners();

    return messenger.showMaterialBanner(
      MaterialBanner(
        content: Text(message, style: TextStyle(color: foreground)),
        backgroundColor: backgroundColor ?? colors.background,
        surfaceTintColor: Colors.transparent,
        dividerColor: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: showIcon
            ? Icon(icon ?? colors.icon, color: iconColor ?? foreground)
            : null,
        forceActionsBelow: forceActionsBelow,
        actions: [
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: actionStyle,
              child: Text(actionLabel),
            ),
          TextButton(
            onPressed: messenger.hideCurrentMaterialBanner,
            style: actionStyle,
            child: Text(dismissLabel),
          ),
        ],
      ),
    );
  }

  static void hide(BuildContext context) =>
      ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
}
