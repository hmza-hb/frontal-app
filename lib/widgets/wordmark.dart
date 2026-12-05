import 'package:frontal/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 22, this.showName = true});

  final double size;
  final bool showName;

  static const double _aspect = 483 / 384;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final mark = Image.asset(
      dark ? 'assets/logo-dark.png' : 'assets/logo-light.png',
      height: size,
      width: size * _aspect,
      filterQuality: FilterQuality.low,
      gaplessPlayback: true,
    );

    if (!showName) {
      return Semantics(label: 'Frontal', child: mark);
    }

    return Semantics(
      label: 'Frontal',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          SizedBox(width: size * 0.36),
          Text(
            'Frontal',
            style: palette.title.copyWith(
              color: palette.ink,
              fontSize: size * 0.88,
              height: 1,
              letterSpacing: -0.45,
              fontVariations: const [FontVariation('wght', 620)],
            ),
          ),
        ],
      ),
    );
  }
}
