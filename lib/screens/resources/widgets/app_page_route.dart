import 'package:flutter/material.dart';

enum AppRouteTransition {
  slideRight,
  slideUp,
  fade,
}

class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({
    required Widget page,
    AppRouteTransition transition = AppRouteTransition.slideRight,
    Duration duration = const Duration(milliseconds: 260),
    RouteSettings? settings,
  }) : super(
          settings: settings,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curve = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );

            switch (transition) {
              case AppRouteTransition.fade:
                return FadeTransition(opacity: curve, child: child);
              case AppRouteTransition.slideUp:
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.08),
                    end: Offset.zero,
                  ).animate(curve),
                  child: FadeTransition(opacity: curve, child: child),
                );
              case AppRouteTransition.slideRight:
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(curve),
                  child: child,
                );
            }
          },
        );
}

Future<T?> pushAnimated<T>(
  BuildContext context,
  Widget page, {
  AppRouteTransition transition = AppRouteTransition.slideRight,
  Duration duration = const Duration(milliseconds: 260),
}) {
  return Navigator.of(context).push<T>(
    AppPageRoute<T>(
      page: page,
      transition: transition,
      duration: duration,
    ),
  );
}
