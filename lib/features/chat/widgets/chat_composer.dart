import 'package:flutter/services.dart';
import 'package:frontal/features/chat/chat_controller.dart';
import 'package:frontal/features/chat/chat_models.dart';
import 'package:frontal/features/chat/widgets/composer_attach_menu.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/widgets/app_icons.dart';
import 'package:frontal/widgets/app_pressable.dart';
import 'package:material_ui/material_ui.dart';

class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSend,
    required this.onAttachAction,
    required this.onVoice,
    required this.enabled,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;
  final ValueChanged<AttachMenuAction> onAttachAction;
  final VoidCallback onVoice;
  final bool enabled;

  static const double _radius = 28;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final chat = ChatScope.of(context);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final hasText = value.text.trim().isNotEmpty;
        focusNode.onKeyEvent = (node, event) {
          if (event is! KeyDownEvent) {
            return KeyEventResult.ignored;
          }
          final enter =
              event.logicalKey == LogicalKeyboardKey.enter ||
              event.logicalKey == LogicalKeyboardKey.numpadEnter;
          if (!enter || HardwareKeyboard.instance.isShiftPressed) {
            return KeyEventResult.ignored;
          }
          if (!enabled || !hasText) {
            return KeyEventResult.ignored;
          }
          onSend();
          return KeyEventResult.handled;
        };
        return DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(_radius),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: enabled,
                  maxLines: 5,
                  minLines: 1,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  style: palette.body,
                  cursorColor: palette.ink,
                  decoration: InputDecoration(
                    hintText: 'Ask anything',
                    hintStyle: palette.body.copyWith(color: palette.inkFaint),
                    border: InputBorder.none,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ComposerAttachMenuButton(
                      enabled: enabled,
                      onSelected: onAttachAction,
                    ),
                    const SizedBox(width: 8),
                    _ModeChip(
                      mode: chat.mode,
                      onTap: () {
                        if (chat.localSession) {
                          chat.exitLocalSession();
                          return;
                        }
                        chat.setMode(
                          chat.mode == InferenceMode.cloud
                              ? InferenceMode.local
                              : InferenceMode.cloud,
                        );
                      },
                    ),
                    const Spacer(),
                    _RoundTool(
                      onTap: enabled ? onVoice : null,
                      semanticLabel: 'Voice',
                      child: AppIcon(
                        AppGlyph.mic,
                        size: 16,
                        color: palette.inkMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _Send(
                      enabled: enabled && hasText,
                      onTap: hasText && enabled ? onSend : () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RoundTool extends StatelessWidget {
  const _RoundTool({
    required this.onTap,
    required this.child,
    required this.semanticLabel,
  });

  final VoidCallback? onTap;
  final Widget child;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onTap,
      enabled: onTap != null,
      borderRadius: BorderRadius.circular(20),
      color: palette.hover,
      hoverColor: palette.press,
      padding: const EdgeInsets.all(8),
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({required this.mode, required this.onTap});

  final InferenceMode mode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final chat = ChatScope.of(context);
    final local = chat.localSession || mode == InferenceMode.local;
    return AppPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      color: palette.hover,
      hoverColor: palette.press,
      padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
      semanticLabel: local ? 'Local' : 'Cloud',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            local ? AppGlyph.local : AppGlyph.cloud,
            size: 15,
            color: palette.ink,
          ),
          const SizedBox(width: 6),
          Text(local ? 'Local' : 'Cloud', style: palette.label),
          const SizedBox(width: 2),
          AppIcon(AppGlyph.chevron, size: 12, color: palette.inkMuted),
        ],
      ),
    );
  }
}

class _Send extends StatelessWidget {
  const _Send({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onTap,
      enabled: enabled,
      borderRadius: BorderRadius.circular(22),
      color: palette.inverse,
      hoverColor: palette.ink,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      semanticLabel: 'Send',
      child: Text(
        'Send',
        style: palette.label.copyWith(color: palette.inverseInk),
      ),
    );
  }
}
