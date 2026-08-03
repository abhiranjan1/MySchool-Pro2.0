import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Application scaffold with optional gradient background and safe area.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.drawer,
    this.endDrawer,
    this.useGradientBackground = false,
    this.gradientColors,
    this.padding,
    this.resizeToAvoidBottomInset = true,
    this.extendBodyBehindAppBar = false,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final Widget? endDrawer;
  final bool useGradientBackground;
  final List<Color>? gradientColors;
  final EdgeInsetsGeometry? padding;
  final bool resizeToAvoidBottomInset;
  final bool extendBodyBehindAppBar;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = gradientColors ??
        (isDark ? AppColors.darkGradient : AppColors.lightGradient);

    Widget content = SafeArea(
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: body,
      ),
    );

    if (useGradientBackground) {
      content = Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: content,
      );
    }

    return Scaffold(
      appBar: appBar,
      drawer: drawer,
      endDrawer: endDrawer,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      backgroundColor: useGradientBackground
          ? Colors.transparent
          : Theme.of(context).scaffoldBackgroundColor,
      body: content,
    );
  }
}
