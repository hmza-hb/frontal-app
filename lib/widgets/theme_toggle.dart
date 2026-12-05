import 'package:material_ui/material_ui.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/theme/theme_controller.dart';
import 'package:frontal/widgets/app_icons.dart';
import 'package:frontal/widgets/app_pressable.dart';

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = ThemeScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final label = dark ? 'Light' : 'Dark';

    return AppPressable(
      onTap: () => theme.toggleLightDark(Theme.of(context).brightness),
      borderRadius: BorderRadius.circular(palette.radiusMd),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      semanticLabel: 'Switch to $label theme',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            dark ? AppGlyph.sun : AppGlyph.moon,
            size: 14,
            color: palette.inkMuted,
          ),
          if (!compact) ...[
            const SizedBox(width: 6),
            Text(label, style: palette.mini.copyWith(color: palette.inkMuted)),
          ],
        ],
      ),
    );
  }
}
