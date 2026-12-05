import 'package:material_ui/material_ui.dart';
import 'package:frontal/theme/app_palette.dart';

enum AppBrightnessPref { system, light, dark }

class ThemeController extends ChangeNotifier {
  ThemeController({
    this._paletteId = kPaletteMono,
    this._brightness = AppBrightnessPref.system,
  });

  String _paletteId;
  AppBrightnessPref _brightness;

  String get paletteId => _paletteId;
  AppBrightnessPref get brightnessPref => _brightness;

  ThemeMode get themeMode => switch (_brightness) {
    AppBrightnessPref.system => ThemeMode.system,
    AppBrightnessPref.light => ThemeMode.light,
    AppBrightnessPref.dark => ThemeMode.dark,
  };

  void setPalette(String id) {
    if (_paletteId == id) {
      return;
    }
    _paletteId = id;
    notifyListeners();
  }

  void setBrightness(AppBrightnessPref pref) {
    if (_brightness == pref) {
      return;
    }
    _brightness = pref;
    notifyListeners();
  }

  void toggleLightDark(Brightness resolved) {
    _brightness = resolved == Brightness.dark
        ? AppBrightnessPref.light
        : AppBrightnessPref.dark;
    notifyListeners();
  }
}

class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    return scope!.notifier!;
  }
}
