import 'package:frontal/features/chat/chat_controller.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/widgets/app_icons.dart';
import 'package:frontal/widgets/app_pressable.dart';
import 'package:frontal/widgets/sidebar_lines_icon.dart';
import 'package:material_ui/material_ui.dart';

class ChatHeader extends StatelessWidget {
  const ChatHeader({
    super.key,
    required this.showMenu,
    required this.onOpenSidebar,
    required this.sidebarOpen,
  });

  final bool showMenu;
  final VoidCallback onOpenSidebar;
  final bool sidebarOpen;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final chat = ChatScope.of(context);
    final local = chat.localSession;
    return Padding(
      padding: EdgeInsets.fromLTRB(showMenu ? 8 : 16, 16, 12, 8),
      child: Row(
        children: [
          if (showMenu)
            AppPressable(
              onTap: onOpenSidebar,
              padding: const EdgeInsets.all(10),
              borderRadius: BorderRadius.circular(8),
              hoverColor: palette.hover,
              semanticLabel: 'Open chats',
              child: SidebarLinesIcon(
                size: 20,
                color: palette.ink,
                open: sidebarOpen,
              ),
            )
          else
            const SizedBox.shrink(),
          const Spacer(),
          _LocalToggle(active: local, onTap: chat.toggleLocalSession),
        ],
      ),
    );
  }
}

class _LocalToggle extends StatelessWidget {
  const _LocalToggle({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final motion = palette.motionOf(context);
    return AppPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      color: active ? palette.surface : const Color(0x00000000),
      hoverColor: active ? palette.hover : palette.hover,
      padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
      semanticLabel: active ? 'Leave Local' : 'Local',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            AppGlyph.local,
            size: 15,
            color: active ? palette.ink : palette.inkMuted,
          ),
          const SizedBox(width: 7),
          AnimatedDefaultTextStyle(
            duration: motion,
            curve: Curves.easeOut,
            style: palette.label.copyWith(
              color: active ? palette.ink : palette.inkMuted,
              fontVariations: [FontVariation('wght', active ? 620 : 480)],
            ),
            child: const Text('Local'),
          ),
        ],
      ),
    );
  }
}
