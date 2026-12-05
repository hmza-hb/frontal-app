import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:frontal/features/chat/chat_controller.dart';
import 'package:frontal/routing/app_router.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/theme/app_theme.dart';
import 'package:frontal/theme/theme_controller.dart';
import 'package:go_router/go_router.dart';

class FrontalApp extends StatefulWidget {
  const FrontalApp({
    super.key,
    this.themeController,
    this.chatController,
    this.initialLocation,
  });

  final ThemeController? themeController;
  final ChatController? chatController;
  final String? initialLocation;

  @override
  State<FrontalApp> createState() => _FrontalAppState();
}

class _FrontalAppState extends State<FrontalApp> {
  late final ThemeController _theme =
      widget.themeController ?? ThemeController();
  late final ChatController _chat = widget.chatController ?? ChatController();
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation ?? AppRoutes.splash,
  );
  late final bool _ownsTheme = widget.themeController == null;
  late final bool _ownsChat = widget.chatController == null;

  @override
  void dispose() {
    _router.dispose();
    if (_ownsTheme) {
      _theme.dispose();
    }
    if (_ownsChat) {
      _chat.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _theme,
      child: ChatScope(
        controller: _chat,
        child: ListenableBuilder(
          listenable: _theme,
          builder: (context, _) {
            return MaterialApp.router(
              title: 'Frontal',
              debugShowCheckedModeBanner: false,
              themeMode: _theme.themeMode,
              theme: AppTheme.light(_theme.paletteId),
              darkTheme: AppTheme.dark(_theme.paletteId),
              routerConfig: _router,
              builder: (context, child) {
                return _SystemOverlay(child: child ?? const SizedBox.shrink());
              },
            );
          },
        ),
      ),
    );
  }
}

class _SystemOverlay extends StatelessWidget {
  const _SystemOverlay({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    precacheImage(const AssetImage('assets/logo-light.png'), context);
    precacheImage(const AssetImage('assets/logo-dark.png'), context);
    final palette = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final overlay = SystemUiOverlayStyle(
      statusBarColor: const Color(0x00000000),
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: palette.canvas,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarDividerColor: const Color(0x00000000),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(value: overlay, child: child);
  }
}
