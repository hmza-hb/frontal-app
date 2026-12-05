import 'package:flutter/services.dart';
import 'package:frontal/features/chat/chat_models.dart';
import 'package:frontal/routing/app_router.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/widgets/app_icons.dart';
import 'package:frontal/widgets/app_pressable.dart';
import 'package:frontal/widgets/hairline.dart';
import 'package:frontal/widgets/menu_label.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ProfileMenuButton extends StatefulWidget {
  const ProfileMenuButton({super.key, this.compact = false});

  final bool compact;

  static const String accountName = 'Muhammad Abdullah Farooqi';

  @override
  State<ProfileMenuButton> createState() => _ProfileMenuButtonState();
}

class _ProfileMenuButtonState extends State<ProfileMenuButton> {
  final GlobalKey _anchorKey = GlobalKey();
  OverlayEntry? _entry;

  static const double _menuWidth = 232;
  static const double _menuHeight = 148;
  static const double _inset = 10;

  bool get _open => _entry != null;

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  void _dismiss() {
    _entry?.remove();
    _entry = null;
    if (mounted) {
      setState(() {});
    }
  }

  void _toggle() {
    if (_open) {
      _dismiss();
      return;
    }
    final rootOverlay = Overlay.of(context, rootOverlay: true);
    final panelOverlay = Overlay.of(context);
    _entry = OverlayEntry(
      builder: (overlayContext) {
        final button =
            _anchorKey.currentContext?.findRenderObject() as RenderBox?;
        final host = panelOverlay.context.findRenderObject() as RenderBox?;
        if (button == null ||
            host == null ||
            !button.attached ||
            !host.attached) {
          return const SizedBox.shrink();
        }
        final bounds = host.localToGlobal(Offset.zero) & host.size;
        final origin = button.localToGlobal(Offset.zero);
        final minLeft = bounds.left + _inset;
        final maxLeft = bounds.right - _menuWidth - _inset;
        final rawLeft = widget.compact
            ? origin.dx + button.size.width + 8
            : origin.dx;
        final left = rawLeft.clamp(
          minLeft,
          maxLeft < minLeft ? minLeft : maxLeft,
        );
        final minTop = bounds.top + _inset;
        final maxTop = bounds.bottom - _menuHeight - _inset;
        final rawTop = widget.compact
            ? origin.dy + button.size.height - _menuHeight
            : origin.dy - _menuHeight - 8;
        final top = rawTop.clamp(minTop, maxTop < minTop ? minTop : maxTop);
        return Stack(
          children: [
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) => _dismiss(),
                child: const ColoredBox(color: Color(0x00000000)),
              ),
            ),
            Positioned(
              left: left,
              top: top,
              width: _menuWidth,
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape): _dismiss,
                },
                child: Focus(
                  autofocus: true,
                  child: _ProfileMenuPanel(
                    name: ProfileMenuButton.accountName,
                    onSettings: () {
                      _dismiss();
                      _toast('Settings are not ready yet.');
                    },
                    onSignOut: () {
                      _dismiss();
                      context.go(AppRoutes.auth);
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    rootOverlay.insert(_entry!);
    setState(() {});
  }

  void _toast(String message) {
    if (!mounted) return;
    final palette = context.palette;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.inverse,
        elevation: 0,
        content: Text(
          message,
          style: palette.small.copyWith(color: palette.inverseInk),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final name = ProfileMenuButton.accountName;
    if (widget.compact) {
      return Tooltip(
        message: name,
        child: AppPressable(
          key: _anchorKey,
          onTap: _toggle,
          borderRadius: BorderRadius.circular(18),
          color: _open ? palette.hover : const Color(0x00000000),
          hoverColor: palette.hover,
          padding: const EdgeInsets.all(4),
          semanticLabel: _open ? 'Close account menu' : 'Account',
          child: _ProfileAvatar(name: name, size: 32),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
      child: AppPressable(
        key: _anchorKey,
        onTap: _toggle,
        borderRadius: BorderRadius.circular(10),
        color: _open ? palette.hover : const Color(0x00000000),
        hoverColor: palette.hover,
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
        semanticLabel: _open ? 'Close account menu' : 'Account',
        child: Row(
          children: [
            _ProfileAvatar(name: name, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: palette.small.copyWith(color: palette.ink),
                  ),
                  const SizedBox(height: 1),
                  Text('Free', style: palette.micro),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedRotation(
              turns: _open ? 0 : 0.5,
              duration: palette.motionOf(context),
              curve: Curves.easeOut,
              child: AppIcon(
                AppGlyph.chevron,
                size: 16,
                color: palette.inkFaint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(size / 2),
        ),
        child: Center(
          child: Text(
            initialsFor(name),
            style: palette.micro.copyWith(color: palette.ink),
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuPanel extends StatelessWidget {
  const _ProfileMenuPanel({
    required this.name,
    required this.onSettings,
    required this.onSignOut,
  });

  final String name;
  final VoidCallback onSettings;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MenuLabel(
                    name,
                    maxLines: 1,
                    style: palette.small.copyWith(color: palette.ink),
                  ),
                  const SizedBox(height: 2),
                  MenuLabel('Free', style: palette.micro),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
              child: Hairline(color: palette.hairline),
            ),
            _ProfileMenuRow(
              glyph: AppGlyph.gear,
              label: 'Settings',
              onTap: onSettings,
            ),
            _ProfileMenuRow(
              glyph: AppGlyph.logout,
              label: 'Sign out',
              onTap: onSignOut,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.glyph,
    required this.label,
    required this.onTap,
  });

  final AppGlyph glyph;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      hoverColor: palette.hover,
      pressedColor: palette.press,
      padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
      semanticLabel: label,
      child: Row(
        children: [
          AppIcon(glyph, size: 15, color: palette.inkMuted),
          const SizedBox(width: 10),
          MenuLabel(label, style: palette.small.copyWith(color: palette.ink)),
        ],
      ),
    );
  }
}
