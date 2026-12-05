import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class SidebarLinesIcon extends StatefulWidget {
  const SidebarLinesIcon({
    super.key,
    this.size = 20,
    required this.color,
    this.open = false,
  });

  final double size;
  final Color color;
  final bool open;

  @override
  State<SidebarLinesIcon> createState() => _SidebarLinesIconState();
}

class _SidebarLinesIconState extends State<SidebarLinesIcon>
    with TickerProviderStateMixin {
  late final AnimationController _morph;
  late final AnimationController _hover;
  bool _over = false;

  @override
  void initState() {
    super.initState();
    _morph = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _hover = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    if (widget.open) {
      _morph.forward();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    _morph.duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 240);
    _hover.duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 180);
  }

  @override
  void didUpdateWidget(covariant SidebarLinesIcon old) {
    super.didUpdateWidget(old);
    if (old.open != widget.open) {
      if (widget.open) {
        _morph.forward();
      } else {
        _morph.reverse();
      }
    }
  }

  @override
  void dispose() {
    _morph.dispose();
    _hover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        if (_over) {
          return;
        }
        _over = true;
        _hover.forward();
      },
      onExit: (_) {
        _over = false;
        _hover.reverse();
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: Listenable.merge([_morph, _hover]),
          builder: (context, _) {
            return CustomPaint(
              painter: _SidebarLinesPainter(
                color: widget.color,
                morph: Curves.easeOutCubic.transform(_morph.value),
                hover: Curves.easeOut.transform(_hover.value),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SidebarLinesPainter extends CustomPainter {
  const _SidebarLinesPainter({
    required this.color,
    required this.morph,
    required this.hover,
  });

  final Color color;
  final double morph;
  final double hover;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height * 0.095
      ..strokeCap = StrokeCap.round;
    final inset = size.width * 0.1;
    final full = size.width - inset * 2;
    final short = full * 0.52;
    final hoverLen = short + (full - short) * hover * 0.55;
    final topLen = full;
    final botLen = hoverLen + (full - hoverLen) * morph;
    final topY = size.height * (0.36 + 0.14 * morph);
    final botY = size.height * (0.64 - 0.14 * morph);
    final topX = size.width / 2;
    final botX =
        inset + botLen / 2 + (size.width / 2 - (inset + botLen / 2)) * morph;

    canvas.save();
    canvas.translate(topX, topY);
    canvas.rotate(morph * math.pi / 4);
    canvas.drawLine(Offset(-topLen / 2, 0), Offset(topLen / 2, 0), paint);
    canvas.restore();

    canvas.save();
    canvas.translate(botX, botY);
    canvas.rotate(-morph * math.pi / 4);
    canvas.drawLine(Offset(-botLen / 2, 0), Offset(botLen / 2, 0), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SidebarLinesPainter old) {
    return old.color != color || old.morph != morph || old.hover != hover;
  }
}
