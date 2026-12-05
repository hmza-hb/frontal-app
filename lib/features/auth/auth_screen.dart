import 'package:material_ui/material_ui.dart';
import 'package:frontal/routing/app_router.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/widgets/app_button.dart';
import 'package:frontal/widgets/app_icons.dart';
import 'package:frontal/widgets/hairline.dart';
import 'package:frontal/widgets/theme_toggle.dart';
import 'package:frontal/widgets/wordmark.dart';
import 'package:go_router/go_router.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 880;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 16, 0),
                  child: Row(
                    children: [
                      const Wordmark(size: 22),
                      const Spacer(),
                      const ThemeToggle(),
                    ],
                  ),
                ),
                Expanded(
                  child: wide
                      ? _WideAuth(
                          onGoogle: () => _enter(context),
                          onSkip: () => _enter(context),
                        )
                      : _CompactAuth(
                          onGoogle: () => _enter(context),
                          onSkip: () => _enter(context),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _enter(BuildContext context) {
    context.go(AppRoutes.modelInstall);
  }
}

class _WideAuth extends StatelessWidget {
  const _WideAuth({required this.onGoogle, required this.onSkip});

  final VoidCallback onGoogle;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 6,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(56, 0, 48, 48),
            child: Align(
              alignment: const Alignment(-1, 0.15),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: const _Headline(),
              ),
            ),
          ),
        ),
        const Hairline(axis: Axis.vertical),
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(48, 0, 56, 48),
            child: Align(
              alignment: const Alignment(-1, 0.2),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: _Actions(onGoogle: onGoogle, onSkip: onSkip),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactAuth extends StatelessWidget {
  const _CompactAuth({required this.onGoogle, required this.onSkip});

  final VoidCallback onGoogle;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Headline(),
          const Spacer(),
          _Actions(onGoogle: onGoogle, onSkip: onSkip),
        ],
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Text(
      'Chat without internet.\nBetter answers when you are online.',
      style: palette.display,
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.onGoogle, required this.onSkip});

  final VoidCallback onGoogle;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppButton(
          label: 'Continue with Google',
          onTap: onGoogle,
          expand: true,
          leading: AppIcon(
            AppGlyph.google,
            size: 15,
            color: palette.inverseInk,
          ),
        ),
        const SizedBox(height: 8),
        AppButton(
          label: 'Skip for now',
          onTap: onSkip,
          variant: AppButtonVariant.ghost,
        ),
        const SizedBox(height: 20),
        Text(
          'Google is only for sign in. Your chats stay on this device.',
          style: palette.mini,
        ),
      ],
    );
  }
}
