# Flutter reusable component kit

A dependency-free Material 3 widget starter kit. Customize each component with plain Color values, rounded corners, size presets and sizing overrides rather than repeating low-level Flutter styles.

## Install

Copy `lib/shared/widgets/` into your existing Flutter project. Optionally copy `lib/examples/component_showcase.dart` and `test/global_widgets_test.dart`. Use the barrel import:

```dart
import 'package:your_app/shared/widgets/global_widgets.dart';
```

Recommended: current stable Flutter with Material 3 enabled.

```dart
MaterialApp(
  theme: ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
  ),
  darkTheme: ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: Brightness.dark,
    ),
  ),
  home: const ComponentShowcase(),
);
```

The showcase is optional. Import it from `lib/examples/component_showcase.dart` if used.

## Component API

| Component | Purpose |
|---|---|
| BaseButton | Filled button, text, icon or both |
| OutlineButton | Outlined button, text, icon or both |
| CustomIconButton | Icon-only button with required tooltip |
| GlobalSnackBar | Floating transient notifications with SnackBarStatus |
| GlobalMaterialBanner | Persistent, top-of-scaffold notification with BannerStatus |
| GlobalChip | Informational, selectable, tappable or removable chip |
| GlobalBadge | Read-only status pill |
| GlobalDropdown<T> | Controlled, generic dropdown |
| GlobalConfirmDialog | Returns true on confirmation, false otherwise |
| GlobalAlertDialog | Presents an informational alert with a dismiss action |
| GlobalDialog.show<T> | Optional custom dialog shell, returns T? |
| HorizontalCard | Horizontal card with optional image, icon or custom media |
| VerticalCard | Vertical card with optional image, icon or custom media |
| GlobalListTile | Reusable rounded native ListTile |
| GlobalSearchBar | Search field with default 350 ms debounce |

Shared styles are defined in `component_styles.dart`. All components use the active Material color scheme for defaults where appropriate. Semantic colors are centrally defined, including dark-mode variants.

### Sizing

| ComponentSize | Base minimum height | Icon size | Horizontal padding |
|---|---:|---:|---:|
| small | 40 | 18 | 12 |
| medium | 48 | 20 | 16 |
| large | 56 | 24 | 20 |

These are presets, not guaranteed exact rendered dimensions. Content, accessibility text, touch targets and Flutter's native constraints can make widgets taller. Explicit `height` is a minimum-height override where exposed; explicit `width` takes precedence over `fullWidth`.

Inputs, cards and list tiles default to full width. Buttons default to content width. Full-width widgets and native dropdowns/cards/list tiles need bounded horizontal constraints. In a Row, use Expanded, Flexible, or a specific width. For example:

```dart
BaseButton(
  text: 'Save',
  icon: Icons.save_outlined,
  backgroundColor: Colors.indigo,
  foregroundColor: Colors.white,
  size: ComponentSize.large,
  fullWidth: true,
  onPressed: () {},
)

BaseButton(
  icon: Icons.add,
  tooltip: 'Add product',
  width: 52,
  onPressed: () {},
)

OutlineButton(
  text: 'Cancel',
  foregroundColor: Colors.indigo,
  borderColor: Colors.indigo,
  onPressed: () {},
)

CustomIconButton(
  icon: Icons.edit,
  tooltip: 'Edit product',
  backgroundColor: Colors.indigo.shade50,
  iconColor: Colors.indigo,
  onPressed: () {},
)
```

A null button callback disables it. Use a tooltip on icon-only buttons.

### Feedback and semantic statuses

```dart
GlobalSnackBar.show(
  context,
  message: 'Product saved.',
  status: SnackBarStatus.success,
);

GlobalMaterialBanner.show(
  context,
  message: 'You are offline.',
  status: BannerStatus.warning,
);

GlobalBadge(
  label: 'Paid',
  status: ComponentStatus.success,
);

GlobalChip(
  label: 'Pending',
  status: ComponentStatus.warning,
);
```

All statuses provide color pairs and corresponding icons; chips and badges use color and explicit label text, and offer optional icons. Supply `backgroundColor`, `foregroundColor` and/or `iconColor` to override the palette. Choose custom color combinations with readable contrast.

Snackbars and banners work through ScaffoldMessenger and require a Scaffold under the messenger. The default is to replace current feedback; pass `replaceCurrent: false` to queue messages. Call the corresponding `hide(context)` method to dismiss.

MaterialBanner remains Flutter's full-width native banner. Its action buttons are rounded, but the native MaterialBanner itself does not expose a shape/radius parameter. For a fully rounded, floating in-page banner, create an inline Material widget instead.

### Generic dropdown

```dart
class Category {
  const Category(this.id, this.name);
  final int id;
  final String name;
}

// In State:
Category? selectedCategory;
final categories = const [
  Category(1, 'Electronics'),
  Category(2, 'Groceries'),
];

// In build:
GlobalDropdown<Category>(
  label: 'Category',
  items: categories,
  value: selectedCategory,
  itemKey: (category) => category.id,
  itemLabel: (category) => category.name,
  onChanged: (category) {
    setState(() => selectedCategory = category);
  },
)
```

Keep the selection in your state (Cubit, Provider, Riverpod, or setState). Supply unique values or unique keys. The ID extractor is optional but recommended for entities loaded from APIs. If the current value no longer matches an available item, the hint appears; update your state as appropriate. Supply `errorText` for externally validated forms; this controlled dropdown is not a FormField and does not run Form.validate() itself.

### Dialogs

```dart
final confirmed = await GlobalConfirmDialog.show(
  context,
  title: 'Delete product?',
  message: 'This action cannot be undone.',
  confirmText: 'Delete',
  destructive: true,
);

if (confirmed) {
  // Dispatch deletion to your state management or controller.
}

await GlobalAlertDialog.show(
  context,
  title: 'Saved',
  message: 'Your changes were saved.',
  status: ComponentStatus.success,
);
```

Use GlobalDialog only when a general interactive dialog is useful (e.g. a form or a custom picker):

```dart
final quantity = await GlobalDialog.show<int>(
  context,
  builder: (dialogContext) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('Choose quantity'),
      BaseButton(
        text: '10',
        onPressed: () => Navigator.of(dialogContext).pop(10),
      ),
    ],
  ),
);
```

It is not required if your application only displays confirmations and simple alerts. Add scrolling to long custom dialog content.

### Cards and list tiles

```dart
HorizontalCard(
  title: 'Wireless keyboard',
  subtitle: '₱1,299',
  image: const AssetImage('assets/images/keyboard.png'),
  // Add the asset to pubspec.yaml before using this example.
  trailing: const Icon(Icons.chevron_right),
  onTap: () {},
)

VerticalCard(
  icon: Icons.inventory_2_outlined,
  title: 'Available products',
  subtitle: '128 units',
  mediaHeight: 96,
)

HorizontalCard(
  title: 'No media',
  subtitle: 'No image, icon or placeholder gap.',
)

VerticalCard(
  title: 'Total orders',
  child: const Text('43'),
  footer: BaseButton(text: 'View orders', fullWidth: true, onPressed: () {}),
)

GlobalListTile(
  title: 'Account settings',
  subtitle: 'Manage profile and preferences',
  icon: Icons.person_outline,
  trailing: const Icon(Icons.chevron_right),
  onTap: () {},
)
```

Cards accept exactly one optional `image` (AssetImage, NetworkImage, FileImage, etc.), `icon`, or custom `media` widget. With none provided, the media area and its adjacent spacing are omitted. Use child/footer/trailing for custom content. Give HorizontalCard and VerticalCard a bounded width in Row or other horizontal layouts.

### Search

```dart
GlobalSearchBar(
  hintText: 'Search products...',
  debounceDuration: const Duration(milliseconds: 350),
  onChanged: (query) {
    // Optional: immediate UI state.
  },
  onSearch: (query) {
    // Runs after typing stops, or when a pending search is submitted.
    // context.read<ProductCubit>().search(query);
  },
)
```

The widget owns/disposes its controller unless you supply one. It cancels the pending debounce timer on disposal, debounces clear-button changes, and flushes pending search on keyboard submit. Initial values are not searched automatically. Programmatic controller changes do not trigger onSearch; dispatch explicitly if wanted. A pending stale query is discarded if its text no longer matches the controller.

Debouncing only delays calls; it does not cancel already running API requests. Implement request cancellation or request ordering in your data/state layer if your backend responses may arrive out of order.

## Validation

The archive contains source, an optional showcase and five widget tests. The authoring environment did not have Flutter or Dart installed, so the tests and analyzer could not be run there.

After copying, run in your Flutter project's root:

```bash
dart format lib/shared/widgets lib/examples test/global_widgets_test.dart
flutter analyze
flutter test test/global_widgets_test.dart
```

Remove `lib/examples` from the format command if you did not copy the showcase. The code targets recent Material 3 Flutter APIs such as WidgetStateProperty, Color.withValues and ColorScheme surface containers. It may require adaptation for older Flutter SDKs.


---

# Full source code


## `lib/shared/widgets/base_button.dart`

```dart
import 'package:flutter/material.dart';

import 'component_styles.dart';

class BaseButton extends StatelessWidget {
  const BaseButton({
    super.key,
    this.text,
    this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.size = ComponentSize.medium,
    this.width,
    this.height,
    this.fullWidth = false,
    this.borderRadius = ComponentStyles.radius,
    this.tooltip,
  }) : assert(text != null || icon != null, 'Provide text or an icon.');

  final String? text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final ComponentSize size;
  final double? width;
  /// Minimum height, so larger accessibility text can still fit.
  final double? height;
  final bool fullWidth;
  final double borderRadius;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        minimumSize: Size(0, height ?? size.minHeight),
        padding: size.padding,
        shape: RoundedRectangleBorder(
          borderRadius: ComponentStyles.rounded(borderRadius),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null)
            Icon(
              icon,
              size: size.iconSize,
              color: onPressed != null ? iconColor : null,
            ),
          if (text != null && icon != null)
            const SizedBox(width: ComponentStyles.gap),
          if (text != null)
            Flexible(child: Text(text!, textAlign: TextAlign.center)),
        ],
      ),
    );
    return ComponentStyles.widthConstrained(
      width: width,
      fullWidth: fullWidth,
      child: tooltip == null ? button : Tooltip(message: tooltip!, child: button),
    );
  }
}
```


## `lib/shared/widgets/card_parts.dart`

```dart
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
        errorBuilder: (_, __, ___) =>
            Center(child: Icon(Icons.broken_image_outlined, color: foreground)),
      );
    } else {
      content = Center(child: Icon(icon, size: iconSize, color: foreground));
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
              color: subtitleColor ??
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
```


## `lib/shared/widgets/component_styles.dart`

```dart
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
```


## `lib/shared/widgets/custom_icon_button.dart`

```dart
import 'package:flutter/material.dart';

import 'component_styles.dart';

class CustomIconButton extends StatelessWidget {
  const CustomIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.size = ComponentSize.medium,
    this.iconSize,
    this.width,
    this.height,
    this.fullWidth = false,
    this.borderRadius = ComponentStyles.radius,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final ComponentSize size;
  final double? iconSize;
  final double? width;
  final double? height;
  final bool fullWidth;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: iconSize ?? size.iconSize,
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor ?? scheme.surfaceContainerHighest,
        foregroundColor: iconColor ?? foregroundColor ?? scheme.onSurfaceVariant,
        disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.08),
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        minimumSize: Size(size.minHeight, height ?? size.minHeight),
        padding: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: ComponentStyles.rounded(borderRadius),
        ),
      ),
    );
    return ComponentStyles.widthConstrained(
      width: width,
      fullWidth: fullWidth,
      child: button,
    );
  }
}
```


## `lib/shared/widgets/global_alert_dialog.dart`

```dart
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
```


## `lib/shared/widgets/global_badge.dart`

```dart
import 'package:flutter/material.dart';

import 'component_styles.dart';

/// Read-only, color-coded badge (e.g. Paid, Pending, Failed).
class GlobalBadge extends StatelessWidget {
  const GlobalBadge({
    super.key,
    required this.label,
    this.status = ComponentStatus.neutral,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.borderColor,
    this.size = ComponentSize.small,
    this.borderRadius = 100,
  });

  final String label;
  final ComponentStatus status;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final ComponentSize size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = StatusColors.from(context, status);
    final foreground = foregroundColor ?? colors.foreground;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.horizontalPadding,
        vertical: size.verticalPadding / 2,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.background,
        borderRadius: ComponentStyles.rounded(borderRadius),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Icon(icon, color: iconColor ?? foreground, size: size.iconSize),
            ),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
```


## `lib/shared/widgets/global_chip.dart`

```dart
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
```


## `lib/shared/widgets/global_confirm_dialog.dart`

```dart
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
```


## `lib/shared/widgets/global_dialog.dart`

```dart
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
```


## `lib/shared/widgets/global_dropdown.dart`

```dart
import 'package:flutter/material.dart';

import 'component_styles.dart';

/// Controlled generic dropdown. The parent owns [value].
///
/// Use [itemKey] when entities are reloaded from an API and identity changes.
class GlobalDropdown<T> extends StatelessWidget {
  const GlobalDropdown({
    super.key,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.value,
    this.itemKey,
    this.label,
    this.hint = 'Select an option',
    this.errorText,
    this.enabled = true,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.borderColor,
    this.menuBackgroundColor,
    this.size = ComponentSize.medium,
    this.width,
    this.height,
    this.fullWidth = true,
    this.borderRadius = ComponentStyles.radius,
    this.menuMaxHeight,
  });

  final List<T> items;
  final T? value;
  final String Function(T) itemLabel;
  final Object Function(T)? itemKey;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final String hint;
  final String? errorText;
  final bool enabled;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final Color? menuBackgroundColor;
  final ComponentSize size;
  final double? width;
  final double? height;
  final bool fullWidth;
  final double borderRadius;
  final double? menuMaxHeight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = foregroundColor ?? scheme.onSurface;
    final edge = ComponentStyles.rounded(borderRadius);
    final active = enabled && onChanged != null && items.isNotEmpty;

    // Native dropdown uses indices internally to avoid object-identity
    // assertions when the selected entity is refreshed.
    Object? keyFor(T item) => itemKey == null ? item : itemKey!(item);
    final selectedValue = value;
    final selectedKey = selectedValue == null ? null : keyFor(selectedValue);
    final index = selectedValue == null
        ? -1
        : items.indexWhere((item) => keyFor(item) == selectedKey);
    assert(
      items.map(keyFor).toSet().length == items.length,
      'Dropdown item values or itemKey results must be unique.',
    );

    final border = OutlineInputBorder(
      borderRadius: edge,
      borderSide: BorderSide(color: borderColor ?? scheme.outlineVariant),
    );

    return ComponentStyles.widthConstrained(
      width: width,
      fullWidth: fullWidth,
      child: InputDecorator(
        isEmpty: index == -1,
        decoration: InputDecoration(
          enabled: active,
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          errorText: errorText,
          filled: true,
          fillColor: backgroundColor ?? scheme.surfaceContainerLow,
          labelStyle: TextStyle(color: foreground),
          contentPadding: size.padding,
          constraints: BoxConstraints(minHeight: height ?? size.minHeight),
          border: border,
          enabledBorder: border,
          disabledBorder: border,
          errorBorder: border.copyWith(
            borderSide: BorderSide(color: scheme.error),
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: index < 0 ? null : index,
            isExpanded: true,
            isDense: true,
            borderRadius: edge,
            menuMaxHeight: menuMaxHeight ?? 320,
            dropdownColor: menuBackgroundColor ?? backgroundColor ?? scheme.surface,
            iconEnabledColor: iconColor ?? foreground,
            iconDisabledColor: scheme.onSurface.withValues(alpha: 0.38),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: foreground),
            hint: Text(
              hint,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: foreground.withValues(alpha: 0.65)),
            ),
            items: List.generate(items.length, (i) => DropdownMenuItem<int>(
              value: i,
              child: Text(itemLabel(items[i]), overflow: TextOverflow.ellipsis),
            )),
            onChanged: active
                ? (i) => onChanged!(i == null ? null : items[i])
                : null,
          ),
        ),
      ),
    );
  }
}
```


## `lib/shared/widgets/global_list_tile.dart`

```dart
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
```


## `lib/shared/widgets/global_material_banner.dart`

```dart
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
```


## `lib/shared/widgets/global_search_bar.dart`

```dart
import 'dart:async';

import 'package:flutter/material.dart';

import 'component_styles.dart';

class GlobalSearchBar extends StatefulWidget {
  const GlobalSearchBar({
    super.key,
    required this.onSearch,
    this.onChanged,
    this.onSubmitted,
    this.controller,
    this.initialValue = '',
    this.hintText = 'Search...',
    this.debounceDuration = const Duration(milliseconds: 350),
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.borderColor,
    this.focusedBorderColor,
    this.size = ComponentSize.medium,
    this.width,
    this.height,
    this.fullWidth = true,
    this.borderRadius = ComponentStyles.radius,
    this.enabled = true,
    this.showClearButton = true,
    this.autofocus = false,
  });

  /// Debounced callback. No HTTP request is made by this widget.
  final ValueChanged<String> onSearch;
  /// Immediate callback for UI state, if needed.
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;
  final String initialValue;
  final String hintText;
  final Duration debounceDuration;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final ComponentSize size;
  final double? width;
  final double? height;
  final bool fullWidth;
  final double borderRadius;
  final bool enabled;
  final bool showClearButton;
  final bool autofocus;

  @override
  State<GlobalSearchBar> createState() => _GlobalSearchBarState();
}

class _GlobalSearchBarState extends State<GlobalSearchBar> {
  TextEditingController? _ownedController;
  Timer? _timer;
  String? _lastDispatchedQuery;

  TextEditingController get _controller => widget.controller ?? _ownedController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _ownedController = TextEditingController(text: widget.initialValue);
    }
  }

  @override
  void didUpdateWidget(covariant GlobalSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _timer?.cancel();
      _lastDispatchedQuery = null;
      if (widget.controller == null) {
        _ownedController = TextEditingController(
          text: oldWidget.controller?.text ?? widget.initialValue,
        );
      } else {
        _ownedController?.dispose();
        _ownedController = null;
      }
    }
    if (!widget.enabled) _timer?.cancel();
  }

  void _handleChanged(String query) {
    _timer?.cancel();
    _timer = Timer(widget.debounceDuration, () {
      if (mounted && widget.enabled && _controller.text == query) {
        _lastDispatchedQuery = query;
        widget.onSearch(query);
      }
    });
    widget.onChanged?.call(query);
  }

  void _submit(String query) {
    // Flush pending work immediately, without repeating an already fired search.
    final pending = _timer?.isActive ?? false;
    _timer?.cancel();
    if (widget.enabled && (pending || _lastDispatchedQuery != query)) {
      _lastDispatchedQuery = query;
      widget.onSearch(query);
    }
    widget.onSubmitted?.call(query);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = widget.foregroundColor ?? scheme.onSurface;
    final iconColor = widget.iconColor ?? scheme.onSurfaceVariant;
    final radius = ComponentStyles.rounded(widget.borderRadius);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: widget.borderColor == null
          ? BorderSide.none
          : BorderSide(color: widget.borderColor!),
    );

    return ComponentStyles.widthConstrained(
      width: widget.width,
      fullWidth: widget.fullWidth,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _controller,
        builder: (context, value, _) => TextField(
          controller: _controller,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          textInputAction: TextInputAction.search,
          onChanged: _handleChanged,
          onSubmitted: _submit,
          style: TextStyle(color: foreground),
          cursorColor: foreground,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(color: foreground.withValues(alpha: 0.6)),
            filled: true,
            fillColor: widget.backgroundColor ?? scheme.surfaceContainerHighest,
            contentPadding: widget.size.padding,
            constraints: BoxConstraints(minHeight: widget.height ?? widget.size.minHeight),
            prefixIcon: Icon(Icons.search, color: iconColor, size: widget.size.iconSize),
            suffixIcon: widget.showClearButton && value.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear search',
                    onPressed: widget.enabled
                        ? () {
                            _controller.clear();
                            _handleChanged('');
                          }
                        : null,
                    icon: Icon(Icons.close, color: iconColor),
                  )
                : null,
            border: border,
            enabledBorder: border,
            disabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: BorderSide(
                color: widget.focusedBorderColor ?? scheme.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```


## `lib/shared/widgets/global_snackbar.dart`

```dart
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
```


## `lib/shared/widgets/global_widgets.dart`

```dart
export 'base_button.dart';
export 'component_styles.dart';
export 'custom_icon_button.dart';
export 'global_alert_dialog.dart';
export 'global_badge.dart';
export 'global_chip.dart';
export 'global_confirm_dialog.dart';
export 'global_dialog.dart';
export 'global_dropdown.dart';
export 'global_list_tile.dart';
export 'global_material_banner.dart';
export 'global_search_bar.dart';
export 'global_snackbar.dart';
export 'horizontal_card.dart';
export 'outline_button.dart';
export 'vertical_card.dart';
```


## `lib/shared/widgets/horizontal_card.dart`

```dart
import 'package:flutter/material.dart';

import 'card_parts.dart';
import 'component_styles.dart';

/// Row layout, suitable for product summaries and compact lists.
class HorizontalCard extends StatelessWidget {
  const HorizontalCard({
    super.key,
    this.title,
    this.subtitle,
    this.child,
    this.trailing,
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
    this.mediaSize = 72,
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
  final Widget? trailing;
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
  final double mediaSize;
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
        child: Row(
          children: [
            if (hasMedia)
              CardMedia(
                image: image,
                icon: icon,
                media: media,
                width: mediaSize,
                height: mediaSize,
                borderRadius: borderRadius / 1.3,
                iconColor: iconColor ?? foregroundColor,
                backgroundColor: mediaBackgroundColor,
                fit: imageFit,
              ),
            if (hasMedia && hasText) const SizedBox(width: 12),
            if (hasText)
              Expanded(
                child: CardTextContent(
                  title: title,
                  subtitle: subtitle,
                  child: child,
                  foregroundColor: foregroundColor,
                  subtitleColor: subtitleColor,
                ),
              )
            else
              const Spacer(),
            if (trailing != null) ...[
              if (hasText) const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
```


## `lib/shared/widgets/outline_button.dart`

```dart
import 'package:flutter/material.dart';

import 'component_styles.dart';

class OutlineButton extends StatelessWidget {
  const OutlineButton({
    super.key,
    this.text,
    this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.borderColor,
    this.borderWidth = 1,
    this.size = ComponentSize.medium,
    this.width,
    this.height,
    this.fullWidth = false,
    this.borderRadius = ComponentStyles.radius,
    this.tooltip,
  }) : assert(text != null || icon != null, 'Provide text or an icon.');

  final String? text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final double borderWidth;
  final ComponentSize size;
  final double? width;
  final double? height;
  final bool fullWidth;
  final double borderRadius;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        minimumSize: Size(0, height ?? size.minHeight),
        padding: size.padding,
        shape: RoundedRectangleBorder(
          borderRadius: ComponentStyles.rounded(borderRadius),
        ),
      ).copyWith(
        side: WidgetStateProperty.resolveWith((states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? scheme.onSurface.withValues(alpha: 0.12)
                  : borderColor ?? foregroundColor ?? scheme.outline,
              width: borderWidth,
            )),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null)
            Icon(
              icon,
              size: size.iconSize,
              color: onPressed != null ? iconColor : null,
            ),
          if (text != null && icon != null)
            const SizedBox(width: ComponentStyles.gap),
          if (text != null)
            Flexible(child: Text(text!, textAlign: TextAlign.center)),
        ],
      ),
    );
    return ComponentStyles.widthConstrained(
      width: width,
      fullWidth: fullWidth,
      child: tooltip == null ? button : Tooltip(message: tooltip!, child: button),
    );
  }
}
```


## `lib/shared/widgets/vertical_card.dart`

```dart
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
```
