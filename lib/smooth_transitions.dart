import 'package:flutter/material.dart';

// =======================================================
//           CUSTOM PAGE ROUTE TRANSITIONS
// =======================================================

/// Fade Transition - Smooth opacity change
class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  FadePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        );
}


/// Slide Transition - Slide from right (iOS style)
class SlideRightRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  SlideRightRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;

            final tween = Tween(begin: begin, end: end)
                .chain(CurveTween(curve: Curves.easeInOut));

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );
}


/// Slide Up Transition - Bottom to top
class SlideUpRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  SlideUpRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 400),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final tween = Tween(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeOutCubic));

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );
}


/// Scale Transition - Zoom in effect
class ScaleRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  ScaleRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final scale = Tween(begin: 0.8, end: 1.0)
                .chain(CurveTween(curve: Curves.easeInOut));

            return ScaleTransition(
              scale: animation.drive(scale),
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          },
        );
}


/// Shared Axis Transition - Material Design 3 style
class SharedAxisRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  SharedAxisRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final slide = Tween(
              begin: const Offset(0.05, 0),
              end: Offset.zero,
            ).animate(animation);

            final fade = CurvedAnimation(
              parent: animation,
              curve: const Interval(0.3, 1.0),
            );

            return SlideTransition(
              position: slide,
              child: FadeTransition(opacity: fade, child: child),
            );
          },
        );
}


// =======================================================
//           NAVIGATION HELPER EXTENSIONS
// =======================================================

extension NavigationExtension on BuildContext {
  /// Navigate with fade transition
  Future<T?> fadeToPage<T>(Widget page) {
    return Navigator.push<T>(this, FadePageRoute(page: page));
  }

  /// Navigate with slide from right
  Future<T?> slideToPage<T>(Widget page) {
    return Navigator.push<T>(
      this,
      SlideRightRoute<T>(page: page),
    );
  }

  /// Navigate with slide up
  Future<T?> slideUpToPage<T>(Widget page) {
    return Navigator.push<T>(this, SlideUpRoute(page: page));
  }

  /// Navigate with scale
  Future<T?> scaleToPage<T>(Widget page) {
    return Navigator.push<T>(this, ScaleRoute(page: page));
  }

  /// Navigate with shared axis
  Future<T?> sharedAxisToPage<T>(Widget page) {
    return Navigator.push<T>(
      this,
      SharedAxisRoute<T>(page: page),
    );
  }

  /// Replace current route with fade
  Future<T?> fadeReplacePage<T>(Widget page) {
    return Navigator.pushReplacement<T, void>(
      this,
      FadePageRoute<T>(page: page),
    );
  }

  /// Replace current route with slide
  Future<T?> slideReplacePage<T>(Widget page) {
    return Navigator.pushReplacement<T, void>(this, SlideRightRoute(page: page));
  }

  /// Replace with shared axis
  Future<T?> sharedAxisReplacePage<T>(Widget page) {
    return Navigator.pushReplacement<T, void>(this, SharedAxisRoute(page: page));
  }
}