import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:chattrix/core/models/conversation_model.dart';

/// Modal bottom sheet showing conversation action options on long press:
/// - Mark as read / unread
/// - Pin / Unpin
/// - Mute / Unmute (with duration options)
/// - Add / Remove from Favorites
/// - Archive
/// - Clear Chat
/// - Delete Conversation
class ChatActionSheet extends StatelessWidget {
  final ConversationModel conversation;
  final ValueChanged<String> onAction;

  const ChatActionSheet({
    super.key,
    required this.conversation,
    required this.onAction,
  });

  static Future<void> show(
    BuildContext context, {
    required ConversationModel conversation,
    required ValueChanged<String> onAction,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ChatActionSheet(
        conversation: conversation,
        onAction: onAction,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = conversation.unreadCount > 0;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),

          // Title
          Text(
            conversation.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),

          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          const SizedBox(height: 6),

          // Mark Read / Unread
          _buildActionItem(
            context,
            icon: hasUnread ? Icons.drafts_outlined : Icons.mark_chat_read_outlined,
            title: hasUnread ? 'Mark as Read' : 'Mark as Unread',
            action: 'toggle_read',
          ),

          // Pin / Unpin
          _buildActionItem(
            context,
            icon: conversation.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            title: conversation.isPinned ? 'Unpin Chat' : 'Pin to Top',
            action: 'toggle_pin',
          ),

          // Mute / Unmute
          _buildActionItem(
            context,
            icon: conversation.isMuted ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
            title: conversation.isMuted ? 'Unmute Notifications' : 'Mute Notifications',
            action: 'toggle_mute',
          ),

          // Favorites
          _buildActionItem(
            context,
            icon: conversation.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
            title: conversation.isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
            action: 'toggle_favorite',
          ),

          // Archive
          _buildActionItem(
            context,
            icon: conversation.isArchived ? Icons.unarchive_outlined : Icons.archive_outlined,
            title: conversation.isArchived ? 'Unarchive Chat' : 'Archive Chat',
            action: 'toggle_archive',
          ),

          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          const SizedBox(height: 6),

          // Delete
          _buildActionItem(
            context,
            icon: Icons.delete_outline_rounded,
            title: 'Delete Conversation',
            action: 'delete',
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String action,
    bool isDestructive = false,
  }) {
    return ListTile(
      dense: true,
      leading: Icon(
        icon,
        color: isDestructive ? const Color(0xFFEF4444) : const Color(0xFF6C4DF6),
        size: 22,
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
          color: isDestructive ? const Color(0xFFEF4444) : Theme.of(context).colorScheme.onSurface,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: () {
        Navigator.of(context).pop();
        onAction(action);
      },
    );
  }
}
