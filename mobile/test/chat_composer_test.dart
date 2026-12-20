import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattrix/core/models/message_model.dart';
import 'package:chattrix/features/chat/message_bubble.dart';
import 'package:chattrix/features/chat/widgets/attachment_bottom_sheet.dart';
import 'package:chattrix/features/chat/widgets/emoji_picker_panel.dart';
import 'package:chattrix/features/chat/widgets/voice_recording_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AttachmentBottomSheet Tests', () {
    testWidgets('renders all 6 attachment options with titles', (tester) async {
      AttachmentType? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttachmentBottomSheet(
              onSelect: (type) => selected = type,
            ),
          ),
        ),
      );

      expect(find.text('Attach'), findsOneWidget);
      expect(find.text('Document'), findsOneWidget);
      expect(find.text('Camera'), findsOneWidget);
      expect(find.text('Gallery'), findsOneWidget);
      expect(find.text('Audio'), findsOneWidget);
      expect(find.text('Location'), findsOneWidget);
      expect(find.text('Contact'), findsOneWidget);

      await tester.tap(find.text('Document'));
      await tester.pump();
      expect(selected, equals(AttachmentType.document));
    });
  });

  group('EmojiPickerPanel Tests', () {
    testWidgets('renders category tabs and triggers onEmojiSelected', (tester) async {
      String? chosenEmoji;
      bool backspaceCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmojiPickerPanel(
              onEmojiSelected: (e) => chosenEmoji = e,
              onBackspace: () => backspaceCalled = true,
            ),
          ),
        ),
      );

      expect(find.byType(TabBar), findsOneWidget);
      expect(find.byIcon(Icons.backspace_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.backspace_outlined));
      await tester.pump();
      expect(backspaceCalled, isTrue);

      expect(find.text('😀'), findsOneWidget);
      await tester.tap(find.text('😀'));
      await tester.pump();
      expect(chosenEmoji, equals('😀'));
    });
  });

  group('VoiceRecordingBar Tests', () {
    testWidgets('renders Recording text, cancel and send buttons', (tester) async {
      bool cancelled = false;
      bool sent = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceRecordingBar(
              onCancel: () => cancelled = true,
              onSend: () => sent = true,
            ),
          ),
        ),
      );

      expect(find.text('Recording'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pump();
      expect(cancelled, isTrue);

      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();
      expect(sent, isTrue);
    });
  });

  group('MessageBubble Rich Media Tests', () {
    testWidgets('renders text message bubble correctly', (tester) async {
      final msg = MessageModel(
        id: 1,
        uuid: 'msg-1',
        conversationId: 10,
        senderId: 99,
        senderName: 'Akilesh',
        senderUsername: 'akilesh',
        messageType: 'TEXT',
        messageText: 'Hello Chattrix!',
        status: 'SENT',
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: MessageBubble(
                message: msg,
                isMe: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Hello Chattrix!'), findsOneWidget);
      expect(find.byIcon(Icons.done_rounded), findsOneWidget);
    });

    testWidgets('renders document message bubble correctly', (tester) async {
      final msg = MessageModel(
        id: 2,
        uuid: 'msg-2',
        conversationId: 10,
        senderId: 99,
        senderName: 'Akilesh',
        senderUsername: 'akilesh',
        messageType: 'DOCUMENT',
        media: MediaMetadata(
          id: 5,
          fileName: 'project_specs.pdf',
          originalName: 'project_specs.pdf',
          mimeType: 'application/pdf',
          fileSize: 204800,
          url: '/uploads/documents/spec.pdf',
        ),
        status: 'DELIVERED',
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: MessageBubble(
                message: msg,
                isMe: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('project_specs.pdf'), findsOneWidget);
      expect(find.text('PDF • 200.0 KB'), findsOneWidget);
      expect(find.byIcon(Icons.picture_as_pdf_rounded), findsOneWidget);
      expect(find.byIcon(Icons.arrow_downward_rounded), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
      expect(find.byIcon(Icons.done_all_rounded), findsOneWidget);
    });

    testWidgets('renders location message bubble correctly', (tester) async {
      final msg = MessageModel(
        id: 3,
        uuid: 'msg-3',
        conversationId: 10,
        senderId: 99,
        senderName: 'Akilesh',
        senderUsername: 'akilesh',
        messageType: 'LOCATION',
        location: LocationMetadata(
          latitude: 12.9716,
          longitude: 77.5946,
          name: 'Bengaluru, India',
        ),
        status: 'READ',
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: MessageBubble(
                message: msg,
                isMe: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Bengaluru, India'), findsOneWidget);
      expect(find.text('View →'), findsOneWidget);
      expect(find.byIcon(Icons.location_on_rounded), findsOneWidget);
      expect(find.byIcon(Icons.done_all_rounded), findsOneWidget);
    });

    testWidgets('renders contact message bubble correctly', (tester) async {
      final msg = MessageModel(
        id: 4,
        uuid: 'msg-4',
        conversationId: 10,
        senderId: 99,
        senderName: 'Akilesh',
        senderUsername: 'akilesh',
        messageType: 'CONTACT',
        contact: ContactMetadata(
          name: 'Akilesh Gurusamy',
          phone: '+91 9876543210',
        ),
        status: 'READ',
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: MessageBubble(
                message: msg,
                isMe: false,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Akilesh Gurusamy'), findsOneWidget);
      expect(find.text('+91 9876543210'), findsOneWidget);
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    });

    testWidgets('renders DOCX document message bubble correctly', (tester) async {
      final msg = MessageModel(
        id: 5,
        uuid: 'msg-5',
        conversationId: 10,
        senderId: 99,
        senderName: 'Akilesh',
        senderUsername: 'akilesh',
        messageType: 'DOCUMENT',
        media: MediaMetadata(
          id: 6,
          fileName: 'Annual_Report.docx',
          originalName: 'Annual_Report.docx',
          mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
          fileSize: 1048576, // 1 MB
          url: 'https://firebasestorage.googleapis.com/v0/b/chattrix-b818b.firebasestorage.app/o/chat_documents%2Freport.docx?alt=media&token=test',
        ),
        status: 'READ',
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: MessageBubble(
                message: msg,
                isMe: false,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Annual_Report.docx'), findsOneWidget);
      expect(find.text('DOCX • 1.0 MB'), findsOneWidget);
      expect(find.byIcon(Icons.description_rounded), findsOneWidget);
      expect(find.byIcon(Icons.arrow_downward_rounded), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
    });
  });
}
