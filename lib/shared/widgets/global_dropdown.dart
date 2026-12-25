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
