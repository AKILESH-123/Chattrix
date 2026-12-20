import 'package:chattrix/core/models/conversation_model.dart';
import 'package:chattrix/core/models/user_model.dart';

/// Provides sample realistic development conversations matching user reference
class SampleChatData {
  static List<ConversationModel> getSampleConversations() {
    final now = DateTime.now();

    return [
      // 1. Priya Sharma
      ConversationModel(
        id: 101,
        uuid: 'sample-conv-101',
        conversationType: 'DIRECT',
        name: 'Priya Sharma',
        image: null,
        unreadCount: 2,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: DateTime(now.year, now.month, now.day, 9, 42),
        directUser: UserModel(
          id: 201,
          uuid: 'user-201',
          email: 'priya@chattrix.app',
          role: 'USER',
          fullName: 'Priya Sharma',
          username: 'priyasharma',
          isOnline: true,
        ),
        lastMessage: MessagePreviewModel(
          id: 501,
          type: 'TEXT',
          text: 'Hey! Are you coming today? 😊',
          senderId: 201,
          status: 'DELIVERED',
          createdAt: DateTime(now.year, now.month, now.day, 9, 42),
        ),
      ),

      // 2. Project Team
      ConversationModel(
        id: 102,
        uuid: 'sample-conv-102',
        conversationType: 'GROUP',
        name: 'Project Team',
        image: null,
        unreadCount: 5,
        isPinned: true,
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: DateTime(now.year, now.month, now.day, 8, 15),
        lastMessage: MessagePreviewModel(
          id: 502,
          type: 'TEXT',
          text: 'Presentation is ready ✅',
          senderId: 202,
          senderName: 'Arun',
          status: 'DELIVERED',
          createdAt: DateTime(now.year, now.month, now.day, 8, 15),
        ),
      ),

      // 3. Arun Kumar
      ConversationModel(
        id: 103,
        uuid: 'sample-conv-103',
        conversationType: 'DIRECT',
        name: 'Arun Kumar',
        image: null,
        unreadCount: 1,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: DateTime(now.year, now.month, now.day, 7, 28),
        directUser: UserModel(
          id: 202,
          uuid: 'user-202',
          email: 'arun@chattrix.app',
          role: 'USER',
          fullName: 'Arun Kumar',
          username: 'arunkumar',
          isOnline: false,
        ),
        lastMessage: MessagePreviewModel(
          id: 503,
          type: 'TEXT',
          text: "Let's meet tomorrow.",
          senderId: 1, // Sent by me
          status: 'READ',
          createdAt: DateTime(now.year, now.month, now.day, 7, 28),
        ),
      ),

      // 4. Design Team
      ConversationModel(
        id: 104,
        uuid: 'sample-conv-104',
        conversationType: 'GROUP',
        name: 'Design Team',
        image: null,
        unreadCount: 0,
        isMuted: true,
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: DateTime(now.year, now.month, now.day, 5, 14),
        lastMessage: MessagePreviewModel(
          id: 504,
          type: 'TEXT',
          text: 'Updated the Figma file.',
          senderId: 1, // Sent by me
          senderName: 'You',
          status: 'DELIVERED',
          createdAt: DateTime(now.year, now.month, now.day, 5, 14),
        ),
      ),

      // 5. Sneha Iyer
      ConversationModel(
        id: 105,
        uuid: 'sample-conv-105',
        conversationType: 'DIRECT',
        name: 'Sneha Iyer',
        image: null,
        unreadCount: 0,
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: DateTime(now.year, now.month, now.day, 4, 36),
        directUser: UserModel(
          id: 203,
          uuid: 'user-203',
          email: 'sneha@chattrix.app',
          role: 'USER',
          fullName: 'Sneha Iyer',
          username: 'snehaiyer',
          isOnline: true,
        ),
        lastMessage: MessagePreviewModel(
          id: 505,
          type: 'IMAGE',
          text: 'Photo',
          senderId: 203,
          status: 'READ',
          createdAt: DateTime(now.year, now.month, now.day, 4, 36),
        ),
      ),

      // 6. Family
      ConversationModel(
        id: 106,
        uuid: 'sample-conv-106',
        conversationType: 'GROUP',
        name: 'Family',
        image: null,
        unreadCount: 3,
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: DateTime(now.year, now.month, now.day, 2, 18),
        lastMessage: MessagePreviewModel(
          id: 506,
          type: 'TEXT',
          text: 'Take care! ❤️',
          senderId: 204,
          senderName: 'Dad',
          status: 'DELIVERED',
          createdAt: DateTime(now.year, now.month, now.day, 2, 18),
        ),
      ),

      // 7. College Friends
      ConversationModel(
        id: 107,
        uuid: 'sample-conv-107',
        conversationType: 'GROUP',
        name: 'College Friends',
        image: null,
        unreadCount: 0,
        isMuted: true,
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: DateTime(now.year, now.month, now.day, 0, 5),
        lastMessage: MessagePreviewModel(
          id: 507,
          type: 'TEXT',
          text: '🎉 Party this weekend?',
          senderId: 205,
          senderName: 'Rahul',
          status: 'READ',
          createdAt: DateTime(now.year, now.month, now.day, 0, 5),
        ),
      ),

      // 8. Chattrix Updates
      ConversationModel(
        id: 108,
        uuid: 'sample-conv-108',
        conversationType: 'DIRECT',
        name: 'Chattrix Updates',
        image: null,
        unreadCount: 1,
        isVerified: true,
        createdAt: now.subtract(const Duration(days: 90)),
        updatedAt: DateTime(now.year, now.month, now.day, 10, 30),
        lastMessage: MessagePreviewModel(
          id: 508,
          type: 'TEXT',
          text: 'New features are coming soon! 🚀',
          senderId: 0,
          status: 'DELIVERED',
          createdAt: DateTime(now.year, now.month, now.day, 10, 30),
        ),
      ),

      // 9. Neo (You)
      ConversationModel(
        id: 109,
        uuid: 'sample-conv-109',
        conversationType: 'DIRECT',
        name: 'Neo (You)',
        image: null,
        unreadCount: 0,
        isPinned: true,
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now.subtract(const Duration(days: 1)),
        lastMessage: MessagePreviewModel(
          id: 509,
          type: 'DOCUMENT',
          text: 'Notes for meeting.pdf',
          senderId: 1,
          status: 'SENT',
          createdAt: now.subtract(const Duration(days: 1)),
        ),
      ),
    ];
  }
}
