import 'package:material_ui/material_ui.dart';

const Duration kAppPageTransitionDuration = Duration(milliseconds: 280);
const Duration kAppPageReverseDuration = Duration(milliseconds: 220);

Widget buildAppPageTransition(
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curved = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  final fade = Tween<double>(begin: 0, end: 1).animate(curved);
  final slide = Tween<Offset>(
    begin: const Offset(0, 0.02),
    end: Offset.zero,
  ).animate(curved);
  return FadeTransition(
    opacity: fade,
    child: SlideTransition(position: slide, child: child),
  );
}
