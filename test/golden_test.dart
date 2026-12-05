import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontal/app.dart';
import 'package:frontal/routing/app_router.dart';
import 'package:frontal/theme/theme_controller.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _loadFonts() async {
  final interBytes = File('assets/fonts/Inter.ttf').readAsBytesSync();
  final inter = FontLoader('Inter');
  inter.addFont(Future<ByteData>.value(ByteData.view(interBytes.buffer)));
  await inter.load();

  final lucide = FontLoader('packages/lucide_icons_flutter/Lucide');
  lucide.addFont(
    rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
  );
  await lucide.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  Future<void> pumpScreen(
    WidgetTester tester, {
    required Size size,
    required String route,
    ThemeController? theme,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      FrontalApp(initialLocation: route, themeController: theme),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('auth desktop light', (tester) async {
    await pumpScreen(
      tester,
      size: const Size(1280, 800),
      route: AppRoutes.auth,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/auth_desktop_light.png'),
    );
  });

  testWidgets('auth desktop dark', (tester) async {
    await pumpScreen(
      tester,
      size: const Size(1280, 800),
      route: AppRoutes.auth,
      theme: ThemeController(brightness: AppBrightnessPref.dark),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/auth_desktop_dark.png'),
    );
  });

  testWidgets('auth compact light', (tester) async {
    await pumpScreen(tester, size: const Size(390, 844), route: AppRoutes.auth);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/auth_compact_light.png'),
    );
  });

  testWidgets('model install desktop', (tester) async {
    await pumpScreen(
      tester,
      size: const Size(1280, 800),
      route: AppRoutes.modelInstall,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/model_install_desktop.png'),
    );
  });

  testWidgets('chat desktop history', (tester) async {
    await pumpScreen(
      tester,
      size: const Size(1280, 800),
      route: AppRoutes.chat,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/chat_desktop.png'),
    );
  });

  testWidgets('chat compact', (tester) async {
    await pumpScreen(tester, size: const Size(390, 844), route: AppRoutes.chat);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/chat_compact.png'),
    );
  });
}
