import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:chattrix/core/constants/app_constants.dart';
import 'package:chattrix/core/models/conversation_model.dart';

/// Conversation Tile matching reference design:
/// - Circular profile avatar with optional online green badge or group badge
/// - Verified badge icon
/// - Contact / Group Name
/// - Rich message previews: Text, Photo (📷), Video (🎥), Voice (🎵), Document (📄)
/// - Checkmark read indicators (✓✓) in purple
/// - Pin icon (📌), Mute icon (🔕)
/// - Purple circular unread badge
/// - Tap to open chat, long-press for action sheet, swipe to archive/delete
class ChatListItem extends StatelessWidget {
  final ConversationModel conversation;
  final int? currentUserId;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback? onSwipeDelete;
  final VoidCallback? onSwipeArchive;

  const ChatListItem({
    super.key,
    required this.conversation,
    this.currentUserId,
    required this.onTap,
    required this.onLongPress,
    this.onSwipeDelete,
    this.onSwipeArchive,
  });

  @override
  Widget build(BuildContext context) {
    final isGroup = conversation.conversationType == 'GROUP';
    final hasUnread = conversation.unreadCount > 0;
    final lastMsg = conversation.lastMessage;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF6B7280);
    final unreadPreviewColor = isDark ? const Color(0xFFF1F5F9) : const Color(0xFF374151);

    return Dismissible(
      key: Key('chat_${conversation.id}'),
      background: Container(
        color: primaryColor,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.archive_outlined, color: Colors.white, size: 24),
      ),
      secondaryBackground: Container(
        color: const Color(0xFFEF4444),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 24),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          onSwipeDelete?.call();
          return false;
        } else {
          onSwipeArchive?.call();
          return false;
        }
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. Profile Avatar with Online / Group Badges
                _buildAvatar(isGroup),

                const SizedBox(width: 14),

                // 2. Middle Column: Name, Verified Badge, Message Preview
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Name Row
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              conversation.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 15.5,
                                fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w600,
                                color: textMain,
                              ),
                            ),
                          ),
                          if (conversation.isVerified) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.verified_rounded,
                              color: primaryColor,
                              size: 16,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),

                      // Message Preview Row (Sender prefix, icons, text, read ticks)
                      Row(
                        children: [
                          // WhatsApp-style Delivery / Read Status Ticks (ONLY if sent by current user)
                          if (lastMsg != null && currentUserId != null && lastMsg.senderId == currentUserId) ...[
                            if (lastMsg.status == 'READ') ...[
                              const Icon(Icons.done_all_rounded, size: 16, color: Color(0xFF38BDF8)),
                              const SizedBox(width: 4),
                            ] else if (lastMsg.status == 'DELIVERED') ...[
                              const Icon(Icons.done_all_rounded, size: 16, color: Color(0xFF9CA3AF)),
                              const SizedBox(width: 4),
                            ] else if (lastMsg.status == 'SENT') ...[
                              const Icon(Icons.done_rounded, size: 16, color: Color(0xFF9CA3AF)),
                              const SizedBox(width: 4),
                            ] else if (lastMsg.status == 'SENDING') ...[
                              const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF9CA3AF)),
                              const SizedBox(width: 4),
                            ],
                          ],

                          // Media Icon preview if not text
                          if (lastMsg != null && lastMsg.type != 'TEXT') ...[
                            _buildMediaIcon(lastMsg.type),
                            const SizedBox(width: 4),
                          ],

                          // Message text
                          Expanded(
                            child: Text(
                              _formatMessagePreview(lastMsg, isGroup),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 13.5,
                                color: hasUnread ? unreadPreviewColor : textSecondary,
                                fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // 3. Right Column: Timestamp & Unread / Pinned / Muted Badges
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Timestamp
                    Text(
                      _formatTime(lastMsg?.createdAt ?? conversation.updatedAt),
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w400,
                        color: hasUnread ? primaryColor : (isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF)),
                      ),
                    ),
                    const SizedBox(height: 5),

                    // Trailing row (Pin, Mute, Unread Badge)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (conversation.isPinned) ...[
                          Icon(Icons.push_pin_rounded, size: 15, color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF)),
                          const SizedBox(width: 4),
                        ],
                        if (conversation.isMuted) ...[
                          Icon(Icons.notifications_off_rounded, size: 15, color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF)),
                          const SizedBox(width: 4),
                        ],
                        if (hasUnread)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryColor.withValues(alpha: isDark ? 0.4 : 0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              conversation.unreadCount > 99 ? '99+' : '${conversation.unreadCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(bool isGroup) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFF3F4F6),
              width: 1.5,
            ),
          ),
          child: ClipOval(
            child: (conversation.image != null && conversation.image!.isNotEmpty)
                ? Image.network(
                    conversation.image!.startsWith('http')
                        ? conversation.image!
                        : '${AppConstants.baseMediaUrl}${conversation.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => _buildFallbackAvatar(isGroup),
                  )
                : _buildFallbackAvatar(isGroup),
          ),
        ),

        // Online green indicator dot
        if (!isGroup && conversation.directUser?.isOnline == true)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),

        // Group members mini badge
        if (isGroup)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFF6C4DF6),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: const Icon(
                Icons.groups_rounded,
                size: 11,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFallbackAvatar(bool isGroup) {
    final colors = [
      const Color(0xFFEDE7FF),
      const Color(0xFFE0E7FF),
      const Color(0xFFF3E8FF),
      const Color(0xFFFCE7F3),
    ];
    final color = colors[conversation.name.hashCode.abs() % colors.length];

    return Container(
      color: color,
      child: Center(
        child: isGroup
            ? const Icon(Icons.groups_rounded, color: Color(0xFF6C4DF6), size: 26)
            : Text(
                conversation.name.isNotEmpty ? conversation.name[0].toUpperCase() : 'C',
                style: GoogleFonts.inter(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF6C4DF6),
                ),
              ),
      ),
    );
  }

  Widget _buildMediaIcon(String type) {
    switch (type) {
      case 'IMAGE':
        return const Icon(Icons.image_rounded, size: 15, color: Color(0xFF6C4DF6));
      case 'VIDEO':
        return const Icon(Icons.videocam_rounded, size: 15, color: Color(0xFF6C4DF6));
      case 'AUDIO':
        return const Icon(Icons.music_note_rounded, size: 15, color: Color(0xFF6C4DF6));
      case 'DOCUMENT':
        return const Icon(Icons.description_rounded, size: 15, color: Color(0xFF6C4DF6));
      case 'LOCATION':
        return const Icon(Icons.location_on_rounded, size: 15, color: Color(0xFF6C4DF6));
      default:
        return const Icon(Icons.insert_drive_file_rounded, size: 15, color: Color(0xFF6C4DF6));
    }
  }

  String _formatMessagePreview(MessagePreviewModel? msg, bool isGroup) {
    if (msg == null) return 'No messages yet';

    final sender = (isGroup && msg.senderName != null && msg.senderName!.isNotEmpty)
        ? '${msg.senderName}: '
        : '';

    if (msg.type == 'IMAGE') return '${sender}Sent a photo';
    if (msg.type == 'VIDEO') return '${sender}Sent a video';
    if (msg.type == 'AUDIO') return '${sender}Voice message';
    if (msg.type == 'DOCUMENT') return '${sender}Document';
    if (msg.type == 'LOCATION') return '${sender}Location';

    return '$sender${msg.text ?? ''}';
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final now = DateTime.now();
    final msgDay = DateTime(local.year, local.month, local.day);
    final today = DateTime(now.year, now.month, now.day);
    final diffDays = today.difference(msgDay).inDays;

    if (diffDays == 0) {
      return DateFormat('h:mm a').format(local);
    } else if (diffDays == 1) {
      return 'Yesterday';
    } else if (diffDays > 1 && diffDays < 7) {
      return DateFormat.EEEE().format(local);
    } else {
      return DateFormat('dd/MM/yyyy').format(local);
    }
  }
}
