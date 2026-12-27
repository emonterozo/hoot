import 'package:material_ui/material_ui.dart';

class SmoothRoute<T> extends PageRouteBuilder<T> {
  SmoothRoute({required WidgetBuilder builder, bool reduceMotion = false})
    : super(
        transitionDuration: reduceMotion ? Duration.zero : const Duration(milliseconds: 350),
        reverseTransitionDuration: reduceMotion ? Duration.zero : const Duration(milliseconds: 350),
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (_, animation, _, child) {
          final curved = animation.drive(CurveTween(curve: Curves.easeOut));

          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(scale: curved.drive(Tween(begin: 0.94, end: 1.0)), child: child),
          );
        },
      );
}
