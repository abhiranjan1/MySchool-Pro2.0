import 'package:flutter/material.dart';

/// Breakpoints for responsive admin / role shells.
abstract final class Breakpoints {
  static const double tablet = 768;
  static const double desktop = 1024;
}

/// Returns true when width is tablet or larger.
bool isTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= Breakpoints.tablet;

/// Returns true when width is desktop or larger.
bool isDesktop(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

/// Picks [tablet] on wide screens, otherwise [phone].
T responsiveValue<T>(
  BuildContext context, {
  required T phone,
  required T tablet,
}) {
  return isTablet(context) ? tablet : phone;
}
