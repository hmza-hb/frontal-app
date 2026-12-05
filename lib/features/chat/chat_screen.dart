import 'package:frontal/features/chat/chat_controller.dart';
import 'package:frontal/routing/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:frontal/features/chat/widgets/chat_composer.dart';
import 'package:frontal/features/chat/widgets/composer_attach_menu.dart';
import 'package:frontal/features/chat/widgets/chat_header.dart';
import 'package:frontal/features/chat/widgets/chat_sidebar.dart';
import 'package:frontal/features/chat/widgets/chat_sidebar_rail.dart';
import 'package:frontal/features/chat/widgets/chat_thread.dart';
import 'package:frontal/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _draft = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _sidebarOpen = false;
  ChatController? _chat;
  int _navGeneration = 0;

  static const Duration _sidebarMotion = Duration(milliseconds: 300);
  static const Curve _sidebarCurve = Curves.easeOutCubic;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final chat = ChatScope.of(context);
    if (!identical(_chat, chat)) {
      _chat?.removeListener(_syncDraft);
      _chat = chat;
      _navGeneration = chat.navGeneration;
      chat.addListener(_syncDraft);
    }
  }

  void _syncDraft() {
    final chat = _chat;
    if (chat == null) {
      return;
    }
    if (_navGeneration == chat.navGeneration) {
      return;
    }
    _navGeneration = chat.navGeneration;
    _draft.clear();
  }

  @override
  void dispose() {
    _chat?.removeListener(_syncDraft);
    _draft.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    final chat = ChatScope.of(context);
    final text = _draft.text;
    _draft.clear();
    chat.send(text);
    _focus.requestFocus();
  }

  void _fill(String prompt) {
    _draft.text = prompt;
    _draft.selection = TextSelection.collapsed(offset: prompt.length);
    _focus.requestFocus();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final palette = context.palette;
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

  void _closeSidebar() => setState(() => _sidebarOpen = false);

  void _openSidebar() => setState(() => _sidebarOpen = true);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final chat = ChatScope.of(context);
    return Scaffold(
      backgroundColor: palette.canvas,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 780;
          final panelWidth = palette.sidebarWidth.clamp(280.0, 340.0);
          final main = _ChatMainPane(
            chat: chat,
            showHeaderMenu: !wide,
            sidebarOpen: _sidebarOpen,
            onOpenSidebar: _openSidebar,
            draft: _draft,
            focus: _focus,
            onFill: _fill,
            onSend: _send,
            onToast: _toast,
            onInstallModel: () => context.go(AppRoutes.modelInstall),
          );

          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _sidebarOpen ? panelWidth : kChatSidebarRailWidth,
                  child: ClipRect(
                    child: AnimatedSwitcher(
                      duration: _sidebarMotion,
                      switchInCurve: _sidebarCurve,
                      switchOutCurve: _sidebarCurve,
                      transitionBuilder: (child, animation) {
                        final curved = CurvedAnimation(
                          parent: animation,
                          curve: _sidebarCurve,
                        );
                        return FadeTransition(opacity: curved, child: child);
                      },
                      child: _sidebarOpen
                          ? ChatSidebar(
                              key: const ValueKey('chat_sidebar'),
                              onClose: _closeSidebar,
                            )
                          : ChatSidebarRail(
                              key: const ValueKey('chat_sidebar_rail'),
                              onExpand: _openSidebar,
                            ),
                    ),
                  ),
                ),
                Expanded(child: main),
              ],
            );
          }

          return Stack(
            children: [
              main,
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: constraints.maxWidth,
                child: IgnorePointer(
                  ignoring: !_sidebarOpen,
                  child: AnimatedSlide(
                    duration: _sidebarMotion,
                    curve: _sidebarCurve,
                    offset: _sidebarOpen ? Offset.zero : const Offset(-1, 0),
                    child: ChatSidebar(onClose: _closeSidebar),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ChatMainPane extends StatelessWidget {
  const _ChatMainPane({
    required this.chat,
    required this.showHeaderMenu,
    required this.sidebarOpen,
    required this.onOpenSidebar,
    required this.draft,
    required this.focus,
    required this.onFill,
    required this.onSend,
    required this.onToast,
    required this.onInstallModel,
  });

  final ChatController chat;
  final bool showHeaderMenu;
  final bool sidebarOpen;
  final VoidCallback onOpenSidebar;
  final TextEditingController draft;
  final FocusNode focus;
  final ValueChanged<String> onFill;
  final VoidCallback onSend;
  final ValueChanged<String> onToast;
  final VoidCallback onInstallModel;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          ChatHeader(
            showMenu: showHeaderMenu,
            onOpenSidebar: onOpenSidebar,
            sidebarOpen: sidebarOpen,
          ),
          Expanded(
            child: ThreadColumn(
              onSuggestion: onFill,
              onInstallModel: onInstallModel,
              composer: ChatComposer(
                controller: draft,
                focusNode: focus,
                onSend: onSend,
                onAttachAction: (action) => onToast(switch (action) {
                  AttachMenuAction.addPhoto => 'Photos are not ready yet.',
                  AttachMenuAction.takePhoto => 'Camera is not ready yet.',
                  AttachMenuAction.attachFile =>
                    'File upload is not ready yet.',
                  AttachMenuAction.connect => 'Connect is not ready yet.',
                }),
                onVoice: () => onToast('Voice is not ready yet.'),
                enabled: !chat.typing,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
