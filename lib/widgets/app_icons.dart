import 'package:frontal/theme/app_palette.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum AppGlyph {
  plus,
  send,
  attach,
  search,
  sidebar,
  menu,
  sun,
  moon,
  google,
  check,
  pause,
  download,
  close,
  chevron,
  local,
  gear,
  doc,
  notes,
  bank,
  mic,
  cloud,
  photo,
  camera,
  connect,
  more,
  pencil,
  share,
  trash,
  logout,
  copy,
  retry,
  branch,
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.glyph, {super.key, this.size = 16, this.color});

  final AppGlyph glyph;
  final double size;
  final Color? color;

  static IconData _data(AppGlyph glyph) {
    return switch (glyph) {
      AppGlyph.plus => LucideIcons.plus,
      AppGlyph.send => LucideIcons.arrowUp,
      AppGlyph.attach => LucideIcons.paperclip,
      AppGlyph.search => LucideIcons.search,
      AppGlyph.sidebar => LucideIcons.panelLeft,
      AppGlyph.menu => LucideIcons.menu,
      AppGlyph.sun => LucideIcons.sun,
      AppGlyph.moon => LucideIcons.moon,
      AppGlyph.check => LucideIcons.check,
      AppGlyph.pause => LucideIcons.pause,
      AppGlyph.download => LucideIcons.download,
      AppGlyph.close => LucideIcons.x,
      AppGlyph.chevron => LucideIcons.chevronDown,
      AppGlyph.local => LucideIcons.glasses,
      AppGlyph.gear => LucideIcons.settings,
      AppGlyph.doc => LucideIcons.fileText,
      AppGlyph.notes => LucideIcons.notebook,
      AppGlyph.bank => LucideIcons.landmark,
      AppGlyph.mic => LucideIcons.mic,
      AppGlyph.cloud => LucideIcons.cloud,
      AppGlyph.google => LucideIcons.globe,
      AppGlyph.photo => LucideIcons.image,
      AppGlyph.camera => LucideIcons.camera,
      AppGlyph.connect => LucideIcons.plug2,
      AppGlyph.more => LucideIcons.ellipsis,
      AppGlyph.pencil => LucideIcons.pencil,
      AppGlyph.share => LucideIcons.share2,
      AppGlyph.trash => LucideIcons.trash2,
      AppGlyph.logout => LucideIcons.logOut,
      AppGlyph.copy => LucideIcons.copy,
      AppGlyph.retry => LucideIcons.rotateCw,
      AppGlyph.branch => LucideIcons.gitBranch,
    };
  }

  @override
  Widget build(BuildContext context) {
    final paintColor = color ?? context.palette.inkMuted;
    if (glyph == AppGlyph.google) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _GoogleMarkPainter(paintColor)),
      );
    }
    return Icon(_data(glyph), size: size, color: paintColor);
  }
}

class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.145
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.36;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      0.18,
      5.2,
      false,
      stroke,
    );
    canvas.drawLine(c, Offset(c.dx + r, c.dy), stroke);
  }

  @override
  bool shouldRepaint(covariant _GoogleMarkPainter old) => old.color != color;
}
