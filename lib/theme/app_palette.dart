import 'package:material_ui/material_ui.dart';

const String kFontFamily = 'Inter';
const String kPaletteMono = 'mono';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.id,
    required this.canvas,
    required this.sidebar,
    required this.surface,
    required this.hover,
    required this.press,
    required this.border,
    required this.hairline,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.inverse,
    required this.inverseInk,
    required this.danger,
    required this.warn,
    required this.ok,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusXl,
    required this.controlHeight,
    required this.rowHeight,
    required this.sidebarWidth,
    required this.threadMaxWidth,
    required this.motion,
  });

  final String id;
  final Color canvas;
  final Color sidebar;
  final Color surface;
  final Color hover;
  final Color press;
  final Color border;
  final Color hairline;
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;
  final Color inverse;
  final Color inverseInk;
  final Color danger;
  final Color warn;
  final Color ok;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusXl;
  final double controlHeight;
  final double rowHeight;
  final double sidebarWidth;
  final double threadMaxWidth;
  final Duration motion;

  static const AppPalette monoLight = AppPalette(
    id: kPaletteMono,
    canvas: Color(0xFFFFFFFF),
    sidebar: Color(0xFFF6F6F6),
    surface: Color(0xFFF0F0F0),
    hover: Color(0xFFE8E8E8),
    press: Color(0xFFDEDEDE),
    border: Color(0xFFD6D6D6),
    hairline: Color(0x14000000),
    ink: Color(0xFF111111),
    inkMuted: Color(0xFF5C5C5C),
    inkFaint: Color(0xFF8A8A8A),
    inverse: Color(0xFF111111),
    inverseInk: Color(0xFFF5F5F5),
    danger: Color(0xFF8F3D36),
    warn: Color(0xFF8A7428),
    ok: Color(0xFF3F6B45),
    radiusSm: 4,
    radiusMd: 6,
    radiusLg: 8,
    radiusXl: 12,
    controlHeight: 32,
    rowHeight: 32,
    sidebarWidth: 300,
    threadMaxWidth: 720,
    motion: Duration(milliseconds: 200),
  );

  static const AppPalette monoDark = AppPalette(
    id: kPaletteMono,
    canvas: Color(0xFF0A0A0A),
    sidebar: Color(0xFF0E0E0E),
    surface: Color(0xFF161616),
    hover: Color(0xFF1C1C1C),
    press: Color(0xFF242424),
    border: Color(0xFF2A2A2A),
    hairline: Color(0x14FFFFFF),
    ink: Color(0xFFF2F2F2),
    inkMuted: Color(0xFF8A8A8A),
    inkFaint: Color(0xFF5C5C5C),
    inverse: Color(0xFFF2F2F2),
    inverseInk: Color(0xFF0A0A0A),
    danger: Color(0xFFC4544A),
    warn: Color(0xFFB89B4A),
    ok: Color(0xFF6A9A6A),
    radiusSm: 4,
    radiusMd: 6,
    radiusLg: 8,
    radiusXl: 12,
    controlHeight: 32,
    rowHeight: 32,
    sidebarWidth: 300,
    threadMaxWidth: 720,
    motion: Duration(milliseconds: 200),
  );

  TextStyle _type({
    required double size,
    required double height,
    required double weight,
    required Color color,
    double tracking = 0,
  }) {
    return TextStyle(
      fontFamily: kFontFamily,
      fontSize: size,
      height: height,
      letterSpacing: tracking,
      color: color,
      fontWeight: FontWeight.w400,
      fontVariations: [FontVariation('wght', weight)],
    );
  }

  TextStyle get display =>
      _type(size: 34, height: 1.08, weight: 600, color: ink, tracking: -0.9);

  TextStyle get headline =>
      _type(size: 22, height: 1.2, weight: 600, color: ink, tracking: -0.5);

  TextStyle get title =>
      _type(size: 15, height: 1.35, weight: 580, color: ink, tracking: -0.2);

  TextStyle get body =>
      _type(size: 15, height: 1.55, weight: 400, color: ink, tracking: -0.1);

  TextStyle get small => _type(size: 13, height: 1.45, weight: 400, color: ink);

  TextStyle get label => _type(size: 13, height: 1.35, weight: 550, color: ink);

  TextStyle get mini =>
      _type(size: 12, height: 1.4, weight: 500, color: inkMuted);

  TextStyle get micro =>
      _type(size: 11, height: 1.35, weight: 500, color: inkFaint);

  Duration motionOf(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return motion;
  }

  @override
  AppPalette copyWith({
    String? id,
    Color? canvas,
    Color? sidebar,
    Color? surface,
    Color? hover,
    Color? press,
    Color? border,
    Color? hairline,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? inverse,
    Color? inverseInk,
    Color? danger,
    Color? warn,
    Color? ok,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusXl,
    double? controlHeight,
    double? rowHeight,
    double? sidebarWidth,
    double? threadMaxWidth,
    Duration? motion,
  }) {
    return AppPalette(
      id: id ?? this.id,
      canvas: canvas ?? this.canvas,
      sidebar: sidebar ?? this.sidebar,
      surface: surface ?? this.surface,
      hover: hover ?? this.hover,
      press: press ?? this.press,
      border: border ?? this.border,
      hairline: hairline ?? this.hairline,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      inverse: inverse ?? this.inverse,
      inverseInk: inverseInk ?? this.inverseInk,
      danger: danger ?? this.danger,
      warn: warn ?? this.warn,
      ok: ok ?? this.ok,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      radiusXl: radiusXl ?? this.radiusXl,
      controlHeight: controlHeight ?? this.controlHeight,
      rowHeight: rowHeight ?? this.rowHeight,
      sidebarWidth: sidebarWidth ?? this.sidebarWidth,
      threadMaxWidth: threadMaxWidth ?? this.threadMaxWidth,
      motion: motion ?? this.motion,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      id: t < 0.5 ? id : other.id,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      hover: Color.lerp(hover, other.hover, t)!,
      press: Color.lerp(press, other.press, t)!,
      border: Color.lerp(border, other.border, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      inverse: Color.lerp(inverse, other.inverse, t)!,
      inverseInk: Color.lerp(inverseInk, other.inverseInk, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      radiusSm: lerpDouble(radiusSm, other.radiusSm, t),
      radiusMd: lerpDouble(radiusMd, other.radiusMd, t),
      radiusLg: lerpDouble(radiusLg, other.radiusLg, t),
      radiusXl: lerpDouble(radiusXl, other.radiusXl, t),
      controlHeight: lerpDouble(controlHeight, other.controlHeight, t),
      rowHeight: lerpDouble(rowHeight, other.rowHeight, t),
      sidebarWidth: lerpDouble(sidebarWidth, other.sidebarWidth, t),
      threadMaxWidth: lerpDouble(threadMaxWidth, other.threadMaxWidth, t),
      motion: t < 0.5 ? motion : other.motion,
    );
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;
}

extension AppPaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
