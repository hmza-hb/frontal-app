import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/widgets/app_icons.dart';
import 'package:frontal/widgets/app_pressable.dart';
import 'package:frontal/widgets/hairline.dart';
import 'package:frontal/widgets/menu_label.dart';
import 'package:material_ui/material_ui.dart';

enum AttachMenuAction { addPhoto, takePhoto, attachFile, connect }

class _AttachChoice {
  const _AttachChoice({
    required this.action,
    required this.glyph,
    required this.label,
  });

  final AttachMenuAction action;
  final AppGlyph glyph;
  final String label;
}

const _media = [
  _AttachChoice(
    action: AttachMenuAction.addPhoto,
    glyph: AppGlyph.photo,
    label: 'Add photo',
  ),
  _AttachChoice(
    action: AttachMenuAction.takePhoto,
    glyph: AppGlyph.camera,
    label: 'Take photo',
  ),
  _AttachChoice(
    action: AttachMenuAction.attachFile,
    glyph: AppGlyph.attach,
    label: 'Attach a file',
  ),
];

const _tools = [
  _AttachChoice(
    action: AttachMenuAction.connect,
    glyph: AppGlyph.connect,
    label: 'Connect',
  ),
];

class ComposerAttachMenuButton extends StatefulWidget {
  const ComposerAttachMenuButton({
    super.key,
    required this.enabled,
    required this.onSelected,
  });

  final bool enabled;
  final ValueChanged<AttachMenuAction> onSelected;

  @override
  State<ComposerAttachMenuButton> createState() =>
      _ComposerAttachMenuButtonState();
}

class _ComposerAttachMenuButtonState extends State<ComposerAttachMenuButton>
    with SingleTickerProviderStateMixin {
  final LayerLink _anchor = LayerLink();
  final FocusNode _menuFocus = FocusNode(debugLabel: 'attach menu');
  OverlayEntry? _entry;
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
    reverseDuration: const Duration(milliseconds: 120),
  );

  @override
  void dispose() {
    _close(immediate: true);
    _motion.dispose();
    _menuFocus.dispose();
    super.dispose();
  }

  void _toggle() {
    if (!widget.enabled) {
      return;
    }
    if (_entry != null) {
      _close();
    } else {
      _open();
    }
  }

  void _open() {
    final overlay = Overlay.of(context, rootOverlay: true);
    final palette = context.palette;
    _motion.duration = palette.motionOf(context) == Duration.zero
        ? Duration.zero
        : const Duration(milliseconds: 160);
    _motion.forward(from: 0);
    _entry = OverlayEntry(
      builder: (overlayContext) {
        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () => _close(),
          },
          child: Focus(
            focusNode: _menuFocus,
            autofocus: true,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (_) => _close(),
                    child: const ColoredBox(color: Color(0x00000000)),
                  ),
                ),
                CompositedTransformFollower(
                  link: _anchor,
                  targetAnchor: Alignment.topLeft,
                  followerAnchor: Alignment.bottomLeft,
                  offset: const Offset(-8, -12),
                  child: _AttachMenuPanel(
                    motion: _motion,
                    onSelect: (action) {
                      _close();
                      widget.onSelected(action);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    overlay.insert(_entry!);
    setState(() {});
  }

  Future<void> _close({bool immediate = false}) async {
    final entry = _entry;
    if (entry == null) {
      return;
    }
    if (immediate || !mounted) {
      entry.remove();
      _entry = null;
      return;
    }
    await _motion.reverse();
    entry.remove();
    _entry = null;
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final open = _entry != null;
    final motion = palette.motionOf(context);
    return CompositedTransformTarget(
      link: _anchor,
      child: AppPressable(
        onTap: widget.enabled ? _toggle : null,
        enabled: widget.enabled,
        borderRadius: BorderRadius.circular(20),
        color: open ? palette.press : palette.hover,
        hoverColor: palette.press,
        padding: const EdgeInsets.all(8),
        semanticLabel: open ? 'Close attach menu' : 'Attach',
        child: AnimatedRotation(
          turns: open ? 0.125 : 0,
          duration: motion,
          curve: Curves.easeOut,
          child: AppIcon(AppGlyph.plus, size: 16, color: palette.ink),
        ),
      ),
    );
  }
}

class _AttachMenuPanel extends StatelessWidget {
  const _AttachMenuPanel({required this.motion, required this.onSelect});

  final Animation<double> motion;
  final ValueChanged<AttachMenuAction> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedBuilder(
      animation: motion,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(motion.value);
        final body = Opacity(opacity: t, child: child);
        if (kIsWeb) {
          return body;
        }
        return Transform.translate(offset: Offset(0, (1 - t) * 6), child: body);
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: palette.border),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 220, maxWidth: 240),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final choice in _media)
                  _AttachMenuRow(
                    choice: choice,
                    onTap: () => onSelect(choice.action),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                  child: Hairline(color: palette.hairline),
                ),
                for (final choice in _tools)
                  _AttachMenuRow(
                    choice: choice,
                    onTap: () => onSelect(choice.action),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AttachMenuRow extends StatelessWidget {
  const _AttachMenuRow({required this.choice, required this.onTap});

  final _AttachChoice choice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      hoverColor: palette.hover,
      pressedColor: palette.press,
      padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
      semanticLabel: choice.label,
      child: Row(
        children: [
          AppIcon(choice.glyph, size: 16, color: palette.inkMuted),
          const SizedBox(width: 12),
          Expanded(
            child: MenuLabel(
              choice.label,
              style: palette.small.copyWith(color: palette.ink),
            ),
          ),
        ],
      ),
    );
  }
}
