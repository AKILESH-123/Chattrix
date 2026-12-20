import 'package:flutter/material.dart';

/// Floating Action Button for composing new chats:
/// - Rounded circle in primary purple (#6C4DF6)
/// - Chat bubble icon with plus mark
/// - Soft shadow
class NewChatFab extends StatelessWidget {
  final VoidCallback onPressed;

  const NewChatFab({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C4DF6).withValues(alpha: 0.4),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FloatingActionButton(
        elevation: 0,
        backgroundColor: const Color(0xFF6C4DF6),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: onPressed,
        child: const Icon(
          Icons.mark_chat_unread_rounded,
          size: 26,
        ),
      ),
    );
  }
}
