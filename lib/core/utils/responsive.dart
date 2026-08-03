import 'package:flutter/material.dart';

/// Responsive layout breakpoints for EduConnect.
abstract final class Breakpoints {
  /// Phone layout: width < 600.
  static const double phone = 600;

  /// Tablet layout: 600 ≤ width < 1024.
  static const double tablet = 1024;

  /// Desktop layout: width ≥ 1024.
  static const double desktop = 1440;
}

/// Device form-factor classification.
enum ScreenType {
  mobile,
  tablet,
  desktop,
}

/// Responsive layout helpers.
abstract final class Responsive {
  Responsive._();

  static ScreenType screenType(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < Breakpoints.phone) return ScreenType.mobile;
    if (width < Breakpoints.tablet) return ScreenType.tablet;
    return ScreenType.desktop;
  }

  static bool isMobile(BuildContext context) =>
      screenType(context) == ScreenType.mobile;

  static bool isTablet(BuildContext context) =>
      screenType(context) == ScreenType.tablet;

  static bool isDesktop(BuildContext context) =>
      screenType(context) == ScreenType.desktop;

  /// Returns [mobile], [tablet], or [desktop] value based on screen width.
  static T value<T>({
    required BuildContext context,
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    final type = screenType(context);
    return switch (type) {
      ScreenType.mobile => mobile,
      ScreenType.tablet => tablet ?? mobile,
      ScreenType.desktop => desktop ?? tablet ?? mobile,
    };
  }

  /// Grid column count adapted to screen size.
  static int gridColumns(BuildContext context) => value(
        context: context,
        mobile: 2,
        tablet: 3,
        desktop: 4,
      );

  /// Horizontal padding adapted to screen size.
  static double horizontalPadding(BuildContext context) => value(
        context: context,
        mobile: 16,
        tablet: 24,
        desktop: 32,
      );

  /// Maximum content width for centered layouts on large screens.
  static double maxContentWidth(BuildContext context) => value(
        context: context,
        mobile: double.infinity,
        tablet: 720,
        desktop: 1200,
      );
}

/// Builds different layouts for mobile, tablet, and desktop.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    final type = Responsive.screenType(context);
    return switch (type) {
      ScreenType.mobile => mobile(context),
      ScreenType.tablet => (tablet ?? mobile)(context),
      ScreenType.desktop => (desktop ?? tablet ?? mobile)(context),
    };
  }
}

/// Constrains child width on large screens and centers it.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: Responsive.maxContentWidth(context),
        ),
        child: Padding(
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: Responsive.horizontalPadding(context),
              ),
          child: child,
        ),
      ),
    );
  }
}
