import 'package:material_ui/material_ui.dart';
import 'package:frontal/theme/app_palette.dart';

class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.onTap,
    required this.child,
    this.enabled = true,
    this.borderRadius,
    this.padding,
    this.color,
    this.hoverColor,
    this.pressedColor,
    this.alignment,
    this.semanticLabel,
    this.onLongPress,
  });

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget child;
  final bool enabled;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? hoverColor;
  final Color? pressedColor;
  final Alignment? alignment;
  final String? semanticLabel;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  final _PressFlags _flags = _PressFlags();

  @override
  void dispose() {
    _flags.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled =
        widget.enabled && (widget.onTap != null || widget.onLongPress != null);
    final radius =
        widget.borderRadius ?? BorderRadius.circular(palette.radiusMd);

    Widget content = ListenableBuilder(
      listenable: _flags,
      builder: (context, child) {
        final Color fill;
        if (!enabled) {
          fill = widget.color ?? const Color(0x00000000);
        } else if (_flags.pressed) {
          fill = widget.pressedColor ?? widget.hoverColor ?? palette.press;
        } else if (_flags.hover) {
          fill = widget.hoverColor ?? palette.hover;
        } else {
          fill = widget.color ?? const Color(0x00000000);
        }
        return AnimatedContainer(
          duration: palette.motionOf(context),
          curve: Curves.easeOut,
          alignment: widget.alignment,
          padding: widget.padding,
          decoration: BoxDecoration(color: fill, borderRadius: radius),
          child: child,
        );
      },
      child: widget.child,
    );

    Widget control = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _flags.setPressed(true) : null,
      onTapUp: enabled ? (_) => _flags.setPressed(false) : null,
      onTapCancel: enabled ? () => _flags.setPressed(false) : null,
      onTap: enabled ? widget.onTap : null,
      onLongPress: enabled ? widget.onLongPress : null,
      child: content,
    );

    if (widget.semanticLabel != null) {
      control = Semantics(
        button: true,
        enabled: enabled,
        label: widget.semanticLabel,
        child: control,
      );
    }

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      hitTestBehavior: HitTestBehavior.opaque,
      onEnter: enabled ? (_) => _flags.setHover(true) : null,
      onExit: enabled
          ? (_) {
              _flags.setHover(false);
              _flags.setPressed(false);
            }
          : null,
      child: control,
    );
  }
}

class _PressFlags extends ChangeNotifier {
  bool hover = false;
  bool pressed = false;

  void setHover(bool value) {
    if (hover == value) return;
    hover = value;
    notifyListeners();
  }

  void setPressed(bool value) {
    if (pressed == value) return;
    pressed = value;
    notifyListeners();
  }
}
