import 'package:frontal/features/chat/chat_controller.dart';
import 'package:frontal/features/chat/widgets/profile_menu.dart';
import 'package:frontal/routing/app_router.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/theme/theme_controller.dart';
import 'package:frontal/widgets/app_icons.dart';
import 'package:frontal/widgets/app_pressable.dart';
import 'package:frontal/widgets/wordmark.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const double kChatSidebarRailWidth = 56;

class ChatSidebarRail extends StatelessWidget {
  const ChatSidebarRail({super.key, required this.onExpand});

  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final chat = ChatScope.of(context);
    final local = chat.localSession;
    final theme = ThemeScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.sidebar,
        border: Border(right: BorderSide(color: palette.hairline)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            _RailLogo(onTap: onExpand),
            const SizedBox(height: 12),
            _RailIcon(
              glyph: AppGlyph.search,
              tooltip: 'Search chats',
              semanticLabel: 'Expand chats',
              onTap: onExpand,
            ),
            const SizedBox(height: 4),
            _RailIcon(
              glyph: AppGlyph.plus,
              tooltip: 'New chat',
              semanticLabel: 'New chat',
              selected: chat.active.messages.isEmpty && !chat.localSession,
              onTap: chat.newChat,
            ),
            const SizedBox(height: 4),
            _RailIcon(
              glyph: AppGlyph.local,
              tooltip: 'Local',
              semanticLabel: 'Local',
              selected: local,
              onTap: () {
                if (!local) {
                  chat.enterLocalSession();
                } else {
                  chat.exitLocalSession();
                }
              },
            ),
            const Spacer(),
            _RailIcon(
              glyph: chat.modelInstalled ? AppGlyph.check : AppGlyph.download,
              tooltip: chat.modelInstalled ? 'Offline model' : 'Download model',
              semanticLabel: chat.modelInstalled
                  ? 'Offline model'
                  : 'Download model',
              onTap: () {
                if (!chat.modelInstalled) {
                  context.go(AppRoutes.modelInstall);
                }
              },
            ),
            const SizedBox(height: 4),
            _RailIcon(
              glyph: dark ? AppGlyph.sun : AppGlyph.moon,
              tooltip: 'Appearance',
              semanticLabel: 'Appearance',
              onTap: () => theme.toggleLightDark(Theme.of(context).brightness),
            ),
            const SizedBox(height: 12),
            const ProfileMenuButton(compact: true),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}

class _RailLogo extends StatelessWidget {
  const _RailLogo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Frontal',
      child: AppPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        hoverColor: context.palette.hover,
        padding: const EdgeInsets.all(8),
        semanticLabel: 'Expand chats',
        child: const Wordmark(size: 20, showName: false),
      ),
    );
  }
}

class _RailIcon extends StatelessWidget {
  const _RailIcon({
    required this.glyph,
    required this.tooltip,
    required this.semanticLabel,
    required this.onTap,
    this.selected = false,
  });

  final AppGlyph glyph;
  final String tooltip;
  final String semanticLabel;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Tooltip(
      message: tooltip,
      child: AppPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        color: selected ? palette.hover : const Color(0x00000000),
        hoverColor: palette.hover,
        padding: const EdgeInsets.all(10),
        semanticLabel: semanticLabel,
        child: AppIcon(
          glyph,
          size: 18,
          color: selected ? palette.ink : palette.inkMuted,
        ),
      ),
    );
  }
}
