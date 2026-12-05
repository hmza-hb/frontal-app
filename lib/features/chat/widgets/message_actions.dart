import 'dart:async';

import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/widgets/app_icons.dart';
import 'package:frontal/widgets/app_pressable.dart';
import 'package:material_ui/material_ui.dart';

class MessageActionSpec {
  const MessageActionSpec({
    required this.glyph,
    required this.label,
    required this.onTap,
    this.reaction,
    this.enabled = true,
  });

  final AppGlyph glyph;
  final String label;
  final Future<void> Function() onTap;
  final String? reaction;
  final bool enabled;
}

class MessageActionBar extends StatefulWidget {
  const MessageActionBar({
    super.key,
    required this.actions,
    required this.alignEnd,
  });

  final List<MessageActionSpec> actions;
  final bool alignEnd;

  @override
  State<MessageActionBar> createState() => _MessageActionBarState();
}

class _MessageActionBarState extends State<MessageActionBar> {
  bool _hover = false;
  String? _reaction;
  Timer? _reactionTimer;

  @override
  void dispose() {
    _reactionTimer?.cancel();
    super.dispose();
  }

  void _flash(String text) {
    _reactionTimer?.cancel();
    setState(() => _reaction = text);
    _reactionTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _reaction = null);
      }
    });
  }

  Future<void> _invoke(MessageActionSpec action) async {
    if (!action.enabled) {
      return;
    }
    await action.onTap();
    final label = action.reaction;
    if (label != null && mounted) {
      _flash(label);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final motion = palette.motionOf(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedOpacity(
        duration: motion,
        opacity: _hover || _reaction != null ? 1 : 0.72,
        child: Row(
          mainAxisAlignment: widget.alignEnd
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            _ActionReaction(text: _reaction, palette: palette, motion: motion),
            if (_reaction != null) SizedBox(width: widget.alignEnd ? 6 : 8),
            for (var i = 0; i < widget.actions.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              _MessageActionIcon(
                action: widget.actions[i],
                onInvoke: () => _invoke(widget.actions[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionReaction extends StatelessWidget {
  const _ActionReaction({
    required this.text,
    required this.palette,
    required this.motion,
  });

  final String? text;
  final AppPalette palette;
  final Duration motion;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: motion == Duration.zero
          ? Duration.zero
          : const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeOut,
      transitionBuilder: (child, animation) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
      child: text == null
          ? const SizedBox.shrink(key: ValueKey<String>('reaction-empty'))
          : Text(
              text!,
              key: ValueKey<String>(text!),
              style: palette.micro.copyWith(
                color: palette.inkFaint,
                fontVariations: const [FontVariation('wght', 520)],
                letterSpacing: 0.1,
              ),
            ),
    );
  }
}

class _MessageActionIcon extends StatelessWidget {
  const _MessageActionIcon({required this.action, required this.onInvoke});

  final MessageActionSpec action;
  final Future<void> Function() onInvoke;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Tooltip(
      message: action.label,
      child: AppPressable(
        onTap: () => onInvoke(),
        enabled: action.enabled,
        borderRadius: BorderRadius.circular(8),
        hoverColor: palette.hover,
        padding: const EdgeInsets.all(6),
        semanticLabel: action.label,
        child: AppIcon(
          action.glyph,
          size: 14,
          color: action.enabled ? palette.inkMuted : palette.inkFaint,
        ),
      ),
    );
  }
}
