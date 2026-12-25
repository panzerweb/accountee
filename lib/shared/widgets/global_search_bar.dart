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
