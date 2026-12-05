import 'package:material_ui/material_ui.dart';
import 'package:frontal/theme/app_palette.dart';

class Hairline extends StatelessWidget {
  const Hairline({super.key, this.axis = Axis.horizontal, this.color});

  final Axis axis;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final paint = color ?? context.palette.hairline;
    if (axis == Axis.horizontal) {
      return ColoredBox(
        color: paint,
        child: const SizedBox(height: 1, width: double.infinity),
      );
    }
    return ColoredBox(
      color: paint,
      child: const SizedBox(width: 1, height: double.infinity),
    );
  }
}
