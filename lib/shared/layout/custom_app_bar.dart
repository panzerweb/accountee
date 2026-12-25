import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isMainScreen;
  final List<Widget>? actions;
  final VoidCallback? onBackPressed;
  final Widget? customLeading;
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key,
    required this.title,
    this.isMainScreen = false,
    this.actions,
    this.onBackPressed,
    this.customLeading,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    // Automatically determine if the route can pop if isMainScreen is false
    final bool canPop = ModalRoute.of(context)?.canPop ?? false;

    return AppBar(
      title: Text(title),
      centerTitle:
          !isMainScreen, // Often left-aligned on main, centered on pushed
      automaticallyImplyLeading: false,
      leading: _buildLeading(context, canPop),
      actions: actions,
      bottom: bottom,
    );
  }

  Widget? _buildLeading(BuildContext context, bool canPop) {
    // 1. Prioritize custom leading widget (e.g., profile avatar or drawer icon)
    if (customLeading != null) return customLeading;

    // 2. Main screen: show drawer menu icon if a Scaffold drawer exists
    if (isMainScreen) {
      return Scaffold.maybeOf(context)?.hasDrawer ?? false
          ? IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            )
          : null;
    }

    // 3. Pushed screen: show back button if navigation stack allows popping
    if (canPop) {
      return IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: onBackPressed ?? () => Navigator.of(context).maybePop(),
      );
    }

    return null;
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));
}
