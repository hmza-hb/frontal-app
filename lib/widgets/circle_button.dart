import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/widgets/app_pressable.dart';
import 'package:material_ui/material_ui.dart';

class CircleButton extends StatelessWidget {
  const CircleButton({
    super.key,
    required this.onTap,
    required this.child,
    this.semanticLabel,
    this.active = false,
    this.size = 44,
  });

  final VoidCallback onTap;
  final Widget child;
  final String? semanticLabel;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(size);
    return AppPressable(
      onTap: onTap,
      borderRadius: radius,
      color: active ? palette.inverse : palette.surface,
      hoverColor: active ? palette.ink : palette.hover,
      pressedColor: active ? palette.inkMuted : palette.press,
      semanticLabel: semanticLabel,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(child: child),
      ),
    );
  }
}
