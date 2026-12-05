import 'package:flutter/services.dart';
import 'package:frontal/widgets/app_button.dart';
import 'package:frontal/features/chat/chat_controller.dart';
import 'package:frontal/features/chat/chat_models.dart';
import 'package:frontal/features/chat/widgets/chat_composer.dart';
import 'package:frontal/features/chat/widgets/message_actions.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/widgets/app_icons.dart';
import 'package:frontal/widgets/app_pressable.dart';
import 'package:frontal/widgets/wordmark.dart';
import 'package:material_ui/material_ui.dart';

class ChatThreadView extends StatelessWidget {
  const ChatThreadView({
    super.key,
    required this.onSuggestion,
    required this.onInstallModel,
  });

  final ValueChanged<String> onSuggestion;
  final VoidCallback onInstallModel;

  @override
  Widget build(BuildContext context) {
    final chat = ChatScope.of(context);
    final thread = chat.active;
    final palette = context.palette;

    if (thread.messages.isEmpty && !chat.typing) {
      if (chat.localSession) {
        return _LocalEmpty(
          modelInstalled: chat.modelInstalled,
          onInstallModel: onInstallModel,
        );
      }
      return _Empty(onSuggestion: onSuggestion);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      itemCount:
          thread.messages.length +
          (chat.typing ? 1 : 0) +
          (chat.localSession ? 1 : 0),
      itemBuilder: (context, index) {
        if (chat.localSession && index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: _LocalBanner(modelInstalled: chat.modelInstalled),
          );
        }
        final msgIndex = chat.localSession ? index - 1 : index;
        if (msgIndex == thread.messages.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Text('Writing', style: palette.mini),
          );
        }
        final message = thread.messages[msgIndex];
        return Padding(
          padding: EdgeInsets.only(top: msgIndex == 0 ? 0 : 22),
          child: _Message(message: message, palette: palette),
        );
      },
    );
  }
}

class _LocalBanner extends StatelessWidget {
  const _LocalBanner({required this.modelInstalled});

  final bool modelInstalled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final body = modelInstalled
        ? 'Local model on this device. Nothing is sent to the cloud. Chats stay here until you delete the app.'
        : 'Install the offline model to use Local. Until then, this chat is only a preview.';
    return Text(body, style: palette.small.copyWith(color: palette.inkMuted));
  }
}

class _LocalEmpty extends StatelessWidget {
  const _LocalEmpty({
    required this.modelInstalled,
    required this.onInstallModel,
  });

  final bool modelInstalled;
  final VoidCallback onInstallModel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: palette.threadMaxWidth * 0.92),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Local',
                style: palette.display.copyWith(
                  fontSize: 28,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                modelInstalled
                    ? 'You are in a local chat. Answers run on this device only. They are never sent to the cloud. Chats are saved on this device and go away if you delete the app.'
                    : 'Local chat needs the offline model on this device. Install it once, then you can chat with no internet.',
                textAlign: TextAlign.center,
                style: palette.body.copyWith(color: palette.inkMuted),
              ),
              if (!modelInstalled) ...[
                const SizedBox(height: 24),
                AppButton(
                  label: 'Install offline model',
                  onTap: onInstallModel,
                  expand: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.message, required this.palette});

  final ChatMessage message;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final chat = ChatScope.of(context);
    final busy = chat.typing;

    if (message.role == ChatRole.user) {
      return _UserMessage(message: message, palette: palette, busy: busy);
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: palette.threadMaxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(message.body, style: palette.body),
            const SizedBox(height: 6),
            MessageActionBar(
              alignEnd: false,
              actions: [
                MessageActionSpec(
                  glyph: AppGlyph.copy,
                  label: 'Copy',
                  reaction: 'Copied!',
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: message.body));
                  },
                ),
                MessageActionSpec(
                  glyph: AppGlyph.retry,
                  label: 'Retry',
                  reaction: 'Retrying',
                  enabled: !busy,
                  onTap: () => chat.retryAssistant(message.id),
                ),
                MessageActionSpec(
                  glyph: AppGlyph.branch,
                  label: 'Branch',
                  reaction: 'Branched!',
                  enabled: !busy,
                  onTap: () async {
                    chat.branchFromAssistant(message.id);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UserMessage extends StatelessWidget {
  const _UserMessage({
    required this.message,
    required this.palette,
    required this.busy,
  });

  final ChatMessage message;
  final AppPalette palette;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final chat = ChatScope.of(context);
    final editing = chat.editingMessageId == message.id;
    final editLocked = chat.editingMessageId != null && !editing;

    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: palette.threadMaxWidth * 0.78),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: editing ? palette.canvas : palette.surface,
                borderRadius: BorderRadius.circular(20),
                border: editing
                    ? Border.all(color: palette.border, width: 1)
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: editing
                    ? _InlinePromptEdit(
                        initial: message.body,
                        palette: palette,
                        onCancel: chat.cancelEdit,
                        onSave: chat.commitEdit,
                      )
                    : SelectableText(message.body, style: palette.body),
              ),
            ),
            if (!editing) ...[
              const SizedBox(height: 6),
              MessageActionBar(
                alignEnd: true,
                actions: [
                  MessageActionSpec(
                    glyph: AppGlyph.copy,
                    label: 'Copy',
                    reaction: 'Copied!',
                    onTap: () async {
                      await Clipboard.setData(
                        ClipboardData(text: message.body),
                      );
                    },
                  ),
                  MessageActionSpec(
                    glyph: AppGlyph.pencil,
                    label: 'Edit',
                    enabled: !busy && !editLocked,
                    onTap: () async {
                      chat.beginEditUserMessage(message.id);
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InlinePromptEdit extends StatefulWidget {
  const _InlinePromptEdit({
    required this.initial,
    required this.palette,
    required this.onCancel,
    required this.onSave,
  });

  final String initial;
  final AppPalette palette;
  final VoidCallback onCancel;
  final Future<void> Function(String text) onSave;

  @override
  State<_InlinePromptEdit> createState() => _InlinePromptEditState();
}

class _InlinePromptEditState extends State<_InlinePromptEdit> {
  late final TextEditingController _field = TextEditingController(
    text: widget.initial,
  );
  late final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _field.selection = TextSelection.collapsed(offset: widget.initial.length);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focus.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _field.text.trim();
    if (text.isEmpty) {
      return;
    }
    await widget.onSave(text);
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onCancel,
        const SingleActivator(LogicalKeyboardKey.enter, control: true): () =>
            _save(),
        const SingleActivator(LogicalKeyboardKey.enter, meta: true): () =>
            _save(),
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _field,
            focusNode: _focus,
            style: palette.body,
            cursorColor: palette.ink,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                label: 'Cancel',
                variant: AppButtonVariant.ghost,
                onTap: widget.onCancel,
              ),
              const SizedBox(width: 8),
              AppButton(label: 'Save', onTap: _save),
            ],
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onSuggestion});

  final ValueChanged<String> onSuggestion;

  static const _prompts = [
    (AppGlyph.doc, 'Explain a past paper in Roman Urdu'),
    (AppGlyph.notes, 'Summarise my lecture notes'),
    (AppGlyph.bank, 'Check an IBAN'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Expanded(
          child: Center(
            child: Opacity(
              opacity: 0.28,
              child: Wordmark(size: 92, showName: false),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 4, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final prompt in _prompts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _PromptChip(
                      glyph: prompt.$1,
                      label: prompt.$2,
                      onTap: () => onSuggestion(prompt.$2),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PromptChip extends StatelessWidget {
  const _PromptChip({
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
      borderRadius: BorderRadius.circular(22),
      color: palette.surface,
      hoverColor: palette.hover,
      padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
      semanticLabel: label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(glyph, size: 15, color: palette.inkMuted),
          const SizedBox(width: 8),
          Text(label, style: palette.small),
        ],
      ),
    );
  }
}

class ThreadColumn extends StatelessWidget {
  const ThreadColumn({
    super.key,
    required this.composer,
    required this.onSuggestion,
    required this.onInstallModel,
  });

  final ChatComposer composer;
  final ValueChanged<String> onSuggestion;
  final VoidCallback onInstallModel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: palette.threadMaxWidth),
        child: Column(
          children: [
            Expanded(
              child: ChatThreadView(
                onSuggestion: onSuggestion,
                onInstallModel: onInstallModel,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: composer,
            ),
          ],
        ),
      ),
    );
  }
}
