import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattrix/core/models/conversation_model.dart';
import 'package:chattrix/screens/chats/chats_screen.dart';
import 'package:chattrix/screens/chats/widgets/chats_header.dart';
import 'package:chattrix/screens/chats/widgets/chat_search_bar.dart';
import 'package:chattrix/screens/chats/widgets/chat_filter_chips.dart';
import 'package:chattrix/screens/chats/widgets/new_chat_fab.dart';
import 'package:chattrix/screens/chats/widgets/chattrix_bottom_nav.dart';

void main() {
  final testConversations = [
    ConversationModel(
      id: 1,
      uuid: 'conv-1',
      conversationType: 'DIRECT',
      name: 'John Doe',
      unreadCount: 2,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      lastMessage: MessagePreviewModel(
        id: 1,
        type: 'TEXT',
        text: 'Hello there!',
        senderId: 2,
        status: 'READ',
        createdAt: DateTime.now(),
      ),
    ),
    ConversationModel(
      id: 2,
      uuid: 'conv-2',
      conversationType: 'GROUP',
      name: 'Mobile Devs',
      unreadCount: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      lastMessage: MessagePreviewModel(
        id: 2,
        type: 'TEXT',
        text: 'Release ready',
        senderId: 3,
        status: 'DELIVERED',
        createdAt: DateTime.now(),
      ),
    ),
  ];

  testWidgets('ChatsScreen renders real conversations and elements', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ChatsScreen(initialConversations: testConversations),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(ChatsHeader), findsOneWidget);
    expect(find.text('Connect. Chat. Stay Close.'), findsOneWidget);

    expect(find.byType(ChatSearchBar), findsOneWidget);
    expect(find.text('Search chats, contacts, messages...'), findsOneWidget);

    expect(find.byType(ChatFilterChips), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Groups'), findsOneWidget);

    // Verify real conversation items
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('Hello there!'), findsOneWidget);
    expect(find.text('Mobile Devs'), findsOneWidget);

    expect(find.byType(NewChatFab), findsOneWidget);
    expect(find.byType(ChattrixBottomNav), findsOneWidget);
  });

  testWidgets('ChatsScreen shows clean empty state when no conversations exist', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ChatsScreen(initialConversations: []),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // When empty, it displays the dedicated empty state
    expect(find.text('No conversations yet'), findsOneWidget);
    expect(find.text('Find a contact to start messaging.'), findsOneWidget);
    expect(find.text('Find Users'), findsOneWidget);
  });
}
