import 'package:frontal/features/chat/chat_controller.dart';
import 'package:frontal/features/chat/chat_models.dart';
import 'package:frontal/features/chat/widgets/profile_menu.dart';
import 'package:frontal/routing/app_router.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:frontal/theme/theme_controller.dart';
import 'package:frontal/widgets/app_icons.dart';
import 'package:frontal/widgets/app_pressable.dart';
import 'package:frontal/widgets/hairline.dart';
import 'package:frontal/widgets/menu_label.dart';
import 'package:frontal/widgets/sidebar_lines_icon.dart';
import 'package:frontal/widgets/wordmark.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ChatSidebar extends StatefulWidget {
  const ChatSidebar({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  State<ChatSidebar> createState() => _ChatSidebarState();
}

class _ChatSidebarState extends State<ChatSidebar> {
  final TextEditingController _search = TextEditingController();

  static const double _gutter = 16;
  static const double _rowRadius = 10;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final chat = ChatScope.of(context);
    final query = _search.text;
    final visible = chat.filtered(query);
    final now = DateTime.now();
    final local = chat.localSession;
    final theme = ThemeScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return _SidebarOverlay(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.sidebar,
          border: Border(right: BorderSide(color: palette.hairline)),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(_gutter - 6, 16, _gutter, 4),
                child: Row(
                  children: [
                    AppPressable(
                      onTap: widget.onClose,
                      padding: const EdgeInsets.all(10),
                      borderRadius: BorderRadius.circular(8),
                      hoverColor: palette.hover,
                      semanticLabel: 'Close chats',
                      child: SidebarLinesIcon(
                        size: 20,
                        color: palette.ink,
                        open: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Wordmark(size: 20),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(_gutter, 12, _gutter, 0),
                child: _SearchField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _gutter - 4),
                child: Column(
                  children: [
                    _NavItem(
                      glyph: AppGlyph.plus,
                      label: 'New chat',
                      selected:
                          chat.active.messages.isEmpty && !chat.localSession,
                      onTap: chat.newChat,
                    ),
                    const SizedBox(height: 2),
                    _NavItem(
                      glyph: AppGlyph.local,
                      label: 'Local',
                      selected: local,
                      onTap: () {
                        if (!local) {
                          chat.enterLocalSession();
                        } else {
                          chat.exitLocalSession();
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: visible.isEmpty
                    ? _EmptyHistory(query: query)
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          _gutter - 4,
                          0,
                          _gutter - 4,
                          16,
                        ),
                        children: [..._grouped(visible, now, chat, palette)],
                      ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: _gutter),
                child: Hairline(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  _gutter - 4,
                  10,
                  _gutter - 4,
                  4,
                ),
                child: Column(
                  children: [
                    _NavItem(
                      glyph: chat.modelInstalled
                          ? AppGlyph.check
                          : AppGlyph.download,
                      label: chat.modelInstalled
                          ? 'Offline model'
                          : 'Download model',
                      onTap: () {
                        if (!chat.modelInstalled) {
                          context.go(AppRoutes.modelInstall);
                        }
                      },
                    ),
                    const SizedBox(height: 2),
                    _NavItem(
                      glyph: dark ? AppGlyph.sun : AppGlyph.moon,
                      label: 'Appearance',
                      trailing: dark ? 'Dark' : 'Light',
                      onTap: () =>
                          theme.toggleLightDark(Theme.of(context).brightness),
                    ),
                  ],
                ),
              ),
              const ProfileMenuButton(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _grouped(
    List<ChatThread> threads,
    DateTime now,
    ChatController chat,
    AppPalette palette,
  ) {
    final phone = MediaQuery.sizeOf(context).width < 780;
    final widgets = <Widget>[];
    ThreadBucket? last;
    for (final thread in threads) {
      if (thread.messages.isEmpty) {
        continue;
      }
      final bucket = bucketFor(thread.updatedAt, now);
      if (bucket != last) {
        widgets.add(
          Padding(
            padding: EdgeInsets.fromLTRB(10, last == null ? 0 : 18, 10, 6),
            child: Text(bucketLabel(bucket), style: palette.micro),
          ),
        );
        last = bucket;
      }
      widgets.add(
        _ThreadRow(
          thread: thread,
          selected: thread.id == chat.activeId && !chat.localSession,
          showActionsButton: !phone,
          onOpen: () {
            chat.select(thread.id);
            if (phone) widget.onClose();
          },
        ),
      );
    }
    return widgets;
  }
}

class _SidebarOverlay extends StatefulWidget {
  const _SidebarOverlay({required this.child});

  final Widget child;

  @override
  State<_SidebarOverlay> createState() => _SidebarOverlayState();
}

class _SidebarOverlayState extends State<_SidebarOverlay> {
  late final OverlayEntry _body = OverlayEntry(
    builder: (context) => widget.child,
  );

  @override
  void didUpdateWidget(covariant _SidebarOverlay old) {
    super.didUpdateWidget(old);
    _body.markNeedsBuild();
  }

  @override
  Widget build(BuildContext context) {
    return Overlay(clipBehavior: Clip.hardEdge, initialEntries: [_body]);
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.onTap,
    this.glyph,
    this.selected = false,
    this.trailing,
  });

  final AppGlyph? glyph;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ink = selected ? palette.ink : palette.inkMuted;
    return AppPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_ChatSidebarState._rowRadius),
      color: selected ? palette.hover : const Color(0x00000000),
      hoverColor: palette.hover,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      semanticLabel: label,
      child: Row(
        children: [
          if (glyph != null) ...[
            AppIcon(glyph!, size: 16, color: ink),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: palette.small.copyWith(
                color: selected ? palette.ink : palette.inkMuted,
                fontVariations: [FontVariation('wght', selected ? 530 : 400)],
              ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: palette.micro.copyWith(color: palette.inkFaint),
            ),
        ],
      ),
    );
  }
}

class _ThreadRow extends StatefulWidget {
  const _ThreadRow({
    required this.thread,
    required this.selected,
    required this.onOpen,
    required this.showActionsButton,
  });

  final ChatThread thread;
  final bool selected;
  final VoidCallback onOpen;
  final bool showActionsButton;

  @override
  State<_ThreadRow> createState() => _ThreadRowState();
}

class _ThreadRowState extends State<_ThreadRow> {
  final GlobalKey _rowKey = GlobalKey();
  bool _hover = false;
  OverlayEntry? _menuEntry;

  @override
  void dispose() {
    _removeMenu();
    super.dispose();
  }

  bool get _showMore =>
      widget.showActionsButton && (_hover || _menuEntry != null);

  void _dismissMenu() {
    _removeMenu();
    if (mounted) setState(() {});
  }

  void _toggleMenu() {
    if (_menuEntry != null) {
      _dismissMenu();
      return;
    }
    final rootOverlay = Overlay.of(context, rootOverlay: true);
    final panelOverlay = Overlay.of(context);
    final buttonBox = _rowKey.currentContext?.findRenderObject() as RenderBox?;
    final host = panelOverlay.context.findRenderObject() as RenderBox?;
    var openAbove = false;
    if (buttonBox != null &&
        host != null &&
        buttonBox.attached &&
        host.attached) {
      final origin = buttonBox.localToGlobal(Offset.zero);
      final bounds = host.localToGlobal(Offset.zero) & host.size;
      final below = bounds.bottom - (origin.dy + buttonBox.size.height);
      openAbove = below < 168;
    }
    _menuEntry = OverlayEntry(
      builder: (overlayContext) {
        final button = _rowKey.currentContext?.findRenderObject() as RenderBox?;
        final host = panelOverlay.context.findRenderObject() as RenderBox?;
        if (button == null ||
            host == null ||
            !button.attached ||
            !host.attached) {
          return const SizedBox.shrink();
        }
        const menuWidth = 188.0;
        const menuHeight = 152.0;
        const inset = 10.0;
        final bounds = host.localToGlobal(Offset.zero) & host.size;
        final origin = button.localToGlobal(Offset.zero);
        final minLeft = bounds.left + inset;
        final maxLeft = bounds.right - menuWidth - inset;
        final left = (origin.dx + button.size.width - menuWidth).clamp(
          minLeft,
          maxLeft < minLeft ? minLeft : maxLeft,
        );
        final rawTop = openAbove
            ? origin.dy - menuHeight - 6
            : origin.dy + button.size.height + 6;
        final minTop = bounds.top + inset;
        final maxTop = bounds.bottom - menuHeight - inset;
        final top = rawTop.clamp(minTop, maxTop < minTop ? minTop : maxTop);
        return Stack(
          children: [
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) => _dismissMenu(),
                child: const ColoredBox(color: Color(0x00000000)),
              ),
            ),
            Positioned(
              left: left,
              top: top,
              width: menuWidth,
              child: _ThreadMenu(
                onRename: () {
                  _dismissMenu();
                  _rename();
                },
                onShare: () {
                  _dismissMenu();
                  _toast('Sharing is not ready yet.');
                },
                onDelete: () {
                  _dismissMenu();
                  _confirmDelete();
                },
              ),
            ),
          ],
        );
      },
    );
    rootOverlay.insert(_menuEntry!);
    setState(() {});
  }

  void _removeMenu() {
    _menuEntry?.remove();
    _menuEntry = null;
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

  Future<void> _rename() async {
    final chat = ChatScope.of(context);
    final field = TextEditingController(text: widget.thread.title);
    final next = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final palette = dialogContext.palette;
        return Dialog(
          backgroundColor: palette.canvas,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: palette.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Rename chat', style: palette.title),
                  const SizedBox(height: 14),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: TextField(
                        controller: field,
                        autofocus: true,
                        style: palette.small,
                        cursorColor: palette.ink,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                        ),
                        onSubmitted: (value) =>
                            Navigator.of(dialogContext).pop(value),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppPressable(
                        onTap: () => Navigator.of(dialogContext).pop(),
                        borderRadius: BorderRadius.circular(8),
                        hoverColor: palette.hover,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        semanticLabel: 'Cancel',
                        child: Text(
                          'Cancel',
                          style: palette.label.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppPressable(
                        onTap: () =>
                            Navigator.of(dialogContext).pop(field.text),
                        borderRadius: BorderRadius.circular(8),
                        color: palette.inverse,
                        hoverColor: palette.ink,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        semanticLabel: 'Rename',
                        child: Text(
                          'Rename',
                          style: palette.label.copyWith(
                            color: palette.inverseInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    field.dispose();
    if (next == null || !mounted) return;
    chat.renameThread(widget.thread.id, next);
  }

  Future<void> _confirmDelete() async {
    final chat = ChatScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final palette = dialogContext.palette;
        return Dialog(
          backgroundColor: palette.canvas,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: palette.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Delete this chat?', style: palette.title),
                  const SizedBox(height: 8),
                  Text(
                    'This removes it from this device.',
                    style: palette.small.copyWith(color: palette.inkMuted),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppPressable(
                        onTap: () => Navigator.of(dialogContext).pop(false),
                        borderRadius: BorderRadius.circular(8),
                        hoverColor: palette.hover,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        semanticLabel: 'Cancel',
                        child: Text(
                          'Cancel',
                          style: palette.label.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppPressable(
                        onTap: () => Navigator.of(dialogContext).pop(true),
                        borderRadius: BorderRadius.circular(8),
                        color: palette.danger,
                        hoverColor: palette.danger,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        semanticLabel: 'Delete',
                        child: Text(
                          'Delete',
                          style: palette.label.copyWith(
                            color: palette.inverseInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (confirmed == true && mounted) {
      chat.deleteThread(widget.thread.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AppPressable(
        key: _rowKey,
        onTap: widget.onOpen,
        onLongPress: widget.showActionsButton ? null : _toggleMenu,
        borderRadius: BorderRadius.circular(_ChatSidebarState._rowRadius),
        color: widget.selected ? palette.hover : const Color(0x00000000),
        hoverColor: palette.hover,
        padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
        semanticLabel: widget.thread.title,
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.thread.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: palette.small.copyWith(
                  color: widget.selected ? palette.ink : palette.inkMuted,
                  fontVariations: [
                    FontVariation('wght', widget.selected ? 530 : 400),
                  ],
                ),
              ),
            ),
            if (widget.showActionsButton)
              AnimatedOpacity(
                duration: palette.motionOf(context),
                opacity: _showMore ? 1 : 0,
                child: IgnorePointer(
                  ignoring: !_showMore,
                  child: AppPressable(
                    onTap: _toggleMenu,
                    borderRadius: BorderRadius.circular(8),
                    hoverColor: palette.press,
                    padding: const EdgeInsets.all(4),
                    semanticLabel: 'Chat actions',
                    child: AppIcon(
                      AppGlyph.more,
                      size: 16,
                      color: palette.inkMuted,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ThreadMenu extends StatelessWidget {
  const _ThreadMenu({
    required this.onRename,
    required this.onShare,
    required this.onDelete,
  });

  final VoidCallback onRename;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: SizedBox(
        width: 188,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ThreadMenuRow(
                glyph: AppGlyph.pencil,
                label: 'Rename',
                onTap: onRename,
              ),
              _ThreadMenuRow(
                glyph: AppGlyph.share,
                label: 'Share',
                onTap: onShare,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                child: Hairline(color: palette.hairline),
              ),
              _ThreadMenuRow(
                glyph: AppGlyph.trash,
                label: 'Delete',
                danger: true,
                onTap: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThreadMenuRow extends StatelessWidget {
  const _ThreadMenuRow({
    required this.glyph,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final AppGlyph glyph;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = danger ? palette.danger : palette.ink;
    return AppPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      hoverColor: palette.hover,
      padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
      semanticLabel: label,
      child: Row(
        children: [
          AppIcon(glyph, size: 15, color: color),
          const SizedBox(width: 10),
          MenuLabel(label, style: palette.small.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            AppIcon(AppGlyph.search, size: 16, color: palette.inkFaint),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                style: palette.small,
                cursorColor: palette.ink,
                decoration: InputDecoration(
                  hintText: 'Search chats',
                  hintStyle: palette.small.copyWith(color: palette.inkFaint),
                  isDense: true,
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final trimmed = query.trim();
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 8, 24, 0),
        child: Text(
          trimmed.isEmpty
              ? 'Chats you start will show up here.'
              : 'No chats match “$trimmed”',
          style: palette.small.copyWith(color: palette.inkMuted),
        ),
      ),
    );
  }
}
