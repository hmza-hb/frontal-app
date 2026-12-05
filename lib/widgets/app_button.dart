import 'package:material_ui/material_ui.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/widgets/app_pressable.dart';

enum AppButtonVariant { solid, outline, ghost }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.variant = AppButtonVariant.solid,
    this.leading,
    this.expand = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final AppButtonVariant variant;
  final Widget? leading;
  final bool expand;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final Color bg;
    final Color hover;
    final Color pressed;
    final Color fg;
    final BoxBorder? border;

    switch (variant) {
      case AppButtonVariant.solid:
        bg = enabled ? palette.inverse : palette.surface;
        hover = palette.ink;
        pressed = palette.inkMuted;
        fg = enabled ? palette.inverseInk : palette.inkFaint;
        border = null;
      case AppButtonVariant.outline:
        bg = const Color(0x00000000);
        hover = palette.hover;
        pressed = palette.press;
        fg = enabled ? palette.ink : palette.inkFaint;
        border = Border.all(color: palette.border, width: 1);
      case AppButtonVariant.ghost:
        bg = const Color(0x00000000);
        hover = palette.hover;
        pressed = palette.press;
        fg = enabled ? palette.inkMuted : palette.inkFaint;
        border = null;
    }

    final radius = BorderRadius.circular(palette.radiusMd);
    final labelStyle = palette.label.copyWith(color: fg);

    Widget inner = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            style: labelStyle,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    inner = SizedBox(
      height: 36,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, border: border),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: leading == null ? 14 : 12),
          child: inner,
        ),
      ),
    );

    if (expand) {
      inner = SizedBox(width: double.infinity, child: inner);
    }

    return AppPressable(
      onTap: onTap,
      enabled: enabled,
      borderRadius: radius,
      color: bg,
      hoverColor: variant == AppButtonVariant.solid ? hover : hover,
      pressedColor: variant == AppButtonVariant.solid ? pressed : pressed,
      semanticLabel: label,
      child: inner,
    );
  }
}
