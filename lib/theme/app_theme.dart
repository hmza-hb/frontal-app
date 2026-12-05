import 'package:material_ui/material_ui.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/theme/fade_page_transitions.dart';
import 'package:frontal/theme/palette_registry.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light(String paletteId) {
    return build(
      palette: PaletteRegistry.resolve(paletteId, Brightness.light),
      brightness: Brightness.light,
    );
  }

  static ThemeData dark(String paletteId) {
    return build(
      palette: PaletteRegistry.resolve(paletteId, Brightness.dark),
      brightness: Brightness.dark,
    );
  }

  static ThemeData build({
    required AppPalette palette,
    required Brightness brightness,
  }) {
    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: kFontFamily,
      splashFactory: NoSplash.splashFactory,
      highlightColor: palette.hover,
      hoverColor: palette.hover,
      scaffoldBackgroundColor: palette.canvas,
      canvasColor: palette.canvas,
      dividerColor: palette.hairline,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: palette.inverse,
        onPrimary: palette.inverseInk,
        secondary: palette.surface,
        onSecondary: palette.ink,
        error: palette.danger,
        onError: palette.inverseInk,
        surface: palette.canvas,
        onSurface: palette.ink,
      ),
    );

    return base.copyWith(
      extensions: [palette],
      textTheme: TextTheme(
        displayLarge: palette.display,
        headlineMedium: palette.headline,
        titleMedium: palette.title,
        bodyMedium: palette.body,
        bodySmall: palette.small,
        labelMedium: palette.label,
        labelSmall: palette.mini,
      ),
      iconTheme: IconThemeData(color: palette.inkMuted, size: 16),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.ink,
        selectionColor: palette.hover,
        selectionHandleColor: palette.inkMuted,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(4),
        thumbColor: WidgetStatePropertyAll(palette.hairline),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadePageTransitionsBuilder(),
          TargetPlatform.iOS: FadePageTransitionsBuilder(),
          TargetPlatform.linux: FadePageTransitionsBuilder(),
          TargetPlatform.macOS: FadePageTransitionsBuilder(),
          TargetPlatform.windows: FadePageTransitionsBuilder(),
        },
      ),
    );
  }
}
