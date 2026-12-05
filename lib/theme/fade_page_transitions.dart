import 'package:frontal/theme/app_page_transitions.dart';
import 'package:material_ui/material_ui.dart';

class FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return buildAppPageTransition(animation, secondaryAnimation, child);
  }
}
