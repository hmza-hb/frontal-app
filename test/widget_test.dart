import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontal/app.dart';
import 'package:frontal/features/chat/widgets/chat_composer.dart';
import 'package:frontal/features/chat/widgets/chat_sidebar.dart';
import 'package:frontal/features/chat/widgets/profile_menu.dart';
import 'package:frontal/routing/app_router.dart';
import 'package:frontal/widgets/wordmark.dart';

void main() {
  testWidgets('splash shows the wordmark then opens auth', (tester) async {
    await tester.pumpWidget(const FrontalApp());
    expect(find.text('Frontal'), findsWidgets);
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('splash keeps the wordmark inside a phone screen', (
    tester,
  ) async {
    const phone = Size(360, 800);
    await tester.binding.setSurfaceSize(phone);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const FrontalApp());
    await tester.pump();
    final rect = tester.getRect(find.byType(Wordmark));
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(phone.width));
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(phone.height));
    expect(rect.center.dx, closeTo(phone.width / 2, 28));
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();
  });

  testWidgets('auth screen is left-aligned product copy, not a badge hero', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const FrontalApp(initialLocation: AppRoutes.auth));
    await tester.pumpAndSettle();
    expect(
      find.text('Chat without internet.\nBetter answers when you are online.'),
      findsOneWidget,
    );
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Skip for now'), findsOneWidget);
    expect(find.textContaining('unlock'), findsNothing);
  });

  testWidgets('google continue opens the model install screen', (tester) async {
    await tester.pumpWidget(const FrontalApp(initialLocation: AppRoutes.auth));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(find.text('Use Frontal offline'), findsOneWidget);
    expect(find.text('Qwen 2.5 3B Q4_K_M'), findsOneWidget);
    expect(find.text('Download'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('skip on model install opens chat with history', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const FrontalApp(initialLocation: AppRoutes.modelInstall),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Expand chats'));
    await tester.pumpAndSettle();
    expect(find.text('New chat'), findsOneWidget);
    expect(find.text('Local'), findsWidgets);
    expect(find.textContaining('past paper chem 2019'), findsWidgets);
    expect(find.textContaining('Muhammad Abdullah Farooqi'), findsOneWidget);
  });

  testWidgets('collapsed rail opens the account menu beside the avatar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const FrontalApp(initialLocation: AppRoutes.chat));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ProfileMenuButton));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('profile menu opens above the account and signs out', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const FrontalApp(initialLocation: AppRoutes.chat));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Expand chats'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Muhammad Abdullah Farooqi'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    await tester.tap(find.text('Ask anything'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsNothing);
    await tester.tap(find.text('Muhammad Abdullah Farooqi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('new chat leaves history and clears the composer', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const FrontalApp(initialLocation: AppRoutes.chat));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Expand chats'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('past paper chem 2019'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Organic wala part'), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byType(ChatComposer),
        matching: find.byType(TextField),
      ),
      'draft text should clear',
    );
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byType(ChatSidebar),
        matching: find.text('New chat'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Explain a past paper in Roman Urdu'), findsOneWidget);
    expect(find.textContaining('Organic wala part'), findsNothing);
    expect(find.text('draft text should clear'), findsNothing);
  });

  testWidgets('new chat from local opens a cloud chat', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const FrontalApp(initialLocation: AppRoutes.chat));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Expand chats'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(ChatSidebar),
        matching: find.text('Local'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Local chat needs the offline model'),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(ChatSidebar),
        matching: find.text('New chat'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Explain a past paper in Roman Urdu'), findsOneWidget);
    expect(
      find.textContaining('Local chat needs the offline model'),
      findsNothing,
    );
  });

  testWidgets('message actions copy, edit, retry, and branch work', (
    tester,
  ) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        return null;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const FrontalApp(initialLocation: AppRoutes.chat));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(ChatComposer),
        matching: find.byType(TextField),
      ),
      'retry test prompt',
    );
    await tester.pump();
    await tester.tap(find.text('Send'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.textContaining('preview'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Copy').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Copied!'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Edit').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('preview'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'edited prompt');
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.text('edited prompt'), findsOneWidget);
    final firstReply = find.textContaining('preview');
    await tester.tap(find.bySemanticsLabel('Retry').first);
    await tester.pump();
    expect(find.text('Writing'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(firstReply, findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Branch').first);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Expand chats'));
    await tester.pumpAndSettle();
    expect(find.textContaining('edited prompt — branch'), findsOneWidget);
  });

  testWidgets('new chat shows quiet suggestions and sends a stub reply', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const FrontalApp(initialLocation: AppRoutes.chat));
    await tester.pumpAndSettle();
    expect(find.text('Ask anything'), findsOneWidget);
    expect(find.text('Explain a past paper in Roman Urdu'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).first,
      'kya yeh IBAN theek hai',
    );
    await tester.pump();
    await tester.tap(find.text('Send'));
    await tester.pump();
    expect(find.text('Writing'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yeh preview hai'), findsOneWidget);
  });

  testWidgets('theme toggle rebuilds screens from palette tokens', (
    tester,
  ) async {
    await tester.pumpWidget(const FrontalApp(initialLocation: AppRoutes.auth));
    await tester.pumpAndSettle();
    expect(find.text('Dark'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(find.text('Light'), findsOneWidget);
  });
}
