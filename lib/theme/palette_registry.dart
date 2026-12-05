import 'package:material_ui/material_ui.dart';
import 'package:frontal/theme/app_palette.dart';

class PaletteRegistry {
  const PaletteRegistry._();

  static const List<String> ids = [kPaletteMono];

  static AppPalette resolve(String id, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    switch (id) {
      case kPaletteMono:
        return dark ? AppPalette.monoDark : AppPalette.monoLight;
    }
    return dark ? AppPalette.monoDark : AppPalette.monoLight;
  }
}
