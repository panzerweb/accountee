import 'package:flutter/material.dart';

abstract final class CustomBottomDialog {
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    WidgetBuilder? footerBuilder,
    String? title,
    String? description,
    bool isDismissible = true,
    bool enableDrag = true,
    bool showCloseButton = true,
    bool scrollable = true,
    double maxHeightFactor = 0.9,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  }) {
    assert(maxHeightFactor > 0 && maxHeightFactor <= 1);

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      useSafeArea: true,
      showDragHandle: enableDrag,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (sheetContext) {
        return AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * maxHeightFactor,
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: padding,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (title != null ||
                            description != null ||
                            showCloseButton) ...[
                          _DialogHeader(
                            title: title,
                            description: description,
                            showCloseButton: showCloseButton,
                          ),
                          const SizedBox(height: 16),
                        ],

                        Flexible(
                          child: scrollable
                              ? SingleChildScrollView(
                                  child: builder(sheetContext),
                                )
                              : builder(sheetContext),
                        ),

                        if (footerBuilder != null) ...[
                          const SizedBox(height: 16),
                          footerBuilder(sheetContext),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _DialogHeader extends StatelessWidget {
  final String? title;
  final String? description;
  final bool showCloseButton;

  const _DialogHeader({
    this.title,
    this.description,
    required this.showCloseButton,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Text(title!, style: theme.textTheme.titleLarge),

              if (description != null) ...[
                const SizedBox(height: 4),
                Text(description!, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),

        if (showCloseButton)
          IconButton(
            tooltip: 'Close dialog',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
      ],
    );
  }
}
