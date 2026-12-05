import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:frontal/routing/app_router.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/widgets/wordmark.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _motion,
    curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
  );
  late final Animation<double> _line = CurvedAnimation(
    parent: _motion,
    curve: const Interval(0.18, 0.62, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _motion.forward();
    Future<void>.delayed(const Duration(milliseconds: 1280), () {
      if (!mounted) {
        return;
      }
      context.go(AppRoutes.auth);
    });
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.canvas,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 780;
          final inset = MediaQuery.paddingOf(context);
          final view = Size(
            math.max(0, constraints.maxWidth - inset.horizontal),
            math.max(0, constraints.maxHeight - inset.vertical),
          );
          return ColoredBox(
            color: palette.canvas,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                inset.left,
                inset.top,
                inset.right,
                inset.bottom,
              ),
              child: AnimatedBuilder(
                animation: _fade,
                builder: (context, child) {
                  return Opacity(opacity: _fade.value, child: child);
                },
                child: _SplashMark(
                  wide: wide,
                  size: _markSize(view, wide),
                  line: _line,
                  color: palette.ink,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  double _markSize(Size view, bool wide) {
    if (wide) {
      return 40;
    }
    final byWidth = view.width * 0.108;
    final byHeight = view.height * 0.07;
    return math.min(byWidth, byHeight).clamp(28.0, 52.0);
  }
}

class _SplashMark extends StatelessWidget {
  const _SplashMark({
    required this.wide,
    required this.size,
    required this.line,
    required this.color,
  });

  final bool wide;
  final double size;
  final Animation<double> line;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final mark = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Wordmark(size: size),
        SizedBox(height: wide ? 16 : 14),
        SizedBox(
          width: wide ? 48 : size * 1.2,
          height: 1,
          child: AnimatedBuilder(
            animation: line,
            builder: (context, _) {
              return Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: line.value,
                  child: ColoredBox(
                    color: color,
                    child: const SizedBox(height: 1, width: double.infinity),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: wide ? 32 : 24,
        vertical: wide ? 28 : 16,
      ),
      child: Align(
        alignment: wide ? const Alignment(-0.72, 0) : const Alignment(0, -0.06),
        child: FittedBox(fit: BoxFit.scaleDown, child: mark),
      ),
    );
  }
}
