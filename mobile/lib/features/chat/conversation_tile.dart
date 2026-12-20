import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/models/conversation_model.dart';
import '../../core/constants/app_constants.dart';
import 'chat_room_screen.dart';

class ConversationTile extends StatelessWidget {
  final ConversationModel conversation;

  const ConversationTile({super.key, required this.conversation});

  @override
  Widget build(BuildContext context) {
    final isGroup = conversation.conversationType == 'GROUP';
    final hasUnread = conversation.unreadCount > 0;
    final lastMsg = conversation.lastMessage;

    String formatTime(DateTime dt) {
      final now = DateTime.now();
      if (now.difference(dt).inDays == 0) {
        return DateFormat.jm().format(dt);
      } else if (now.difference(dt).inDays < 7) {
        return DateFormat.E().format(dt);
      } else {
        return DateFormat.MMMd().format(dt);
      }
    }

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChatRoomScreen(conversation: conversation),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Avatar with online badge
            Stack(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFEDE7FF),
                      width: 1.5,
                    ),
                  ),
                  child: ClipOval(
                    child: Builder(builder: (context) {
                      final rawImage = (conversation.image != null && conversation.image!.trim().isNotEmpty)
                          ? conversation.image
                          : conversation.directUser?.profileImage;
                      final resolvedUrl = _resolveImageUrl(rawImage);
                      if (resolvedUrl.isNotEmpty) {
                        return Image.network(
                          resolvedUrl,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => _buildFallbackAvatar(conversation, isGroup),
                        );
                      }
                      return _buildFallbackAvatar(conversation, isGroup);
                    }),
                  ),
                ),
                if (!isGroup && conversation.directUser?.isOnline == true)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          conversation.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: hasUnread
                                ? FontWeight.bold
                                : FontWeight.w600,
                            color: const Color(0xFF0F172A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (lastMsg != null)
                        Text(
                          formatTime(lastMsg.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: hasUnread
                                ? const Color(0xFF4F46E5)
                                : const Color(0xFF94A3B8),
                            fontWeight: hasUnread
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (lastMsg != null && lastMsg.type != 'TEXT') ...[
                        Icon(
                          lastMsg.type == 'IMAGE'
                              ? Icons.image_rounded
                              : lastMsg.type == 'VIDEO'
                              ? Icons.videocam_rounded
                              : lastMsg.type == 'AUDIO'
                              ? Icons.mic_rounded
                              : Icons.insert_drive_file_rounded,
                          size: 14,
                          color: const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          lastMsg?.text ??
                              (lastMsg != null
                                  ? lastMsg.type
                                  : 'No messages yet'),
                          style: TextStyle(
                            fontSize: 13,
                            color: hasUnread
                                ? const Color(0xFF1E293B)
                                : const Color(0xFF64748B),
                            fontWeight: hasUnread
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasUnread)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            conversation.unreadCount.toString(),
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
            ),
          ],
        ),
      ),
    );
  }

  String _resolveImageUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return '';
    final trimmed = rawUrl.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final base = AppConstants.baseMediaUrl.endsWith('/')
        ? AppConstants.baseMediaUrl.substring(0, AppConstants.baseMediaUrl.length - 1)
        : AppConstants.baseMediaUrl;
    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$base$path';
  }

  Widget _buildFallbackAvatar(ConversationModel conversation, bool isGroup) {
    if (isGroup) {
      return Container(
        color: const Color(0xFFEDE7FF),
        child: const Center(
          child: Icon(Icons.groups_rounded, color: Color(0xFF6C4DF6), size: 28),
        ),
      );
    }
    final name = conversation.name.trim();
    String initials = 'C';
    if (name.isNotEmpty) {
      final parts = name.split(RegExp(r'\s+'));
      if (parts.length > 1 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else {
        initials = name[0].toUpperCase();
      }
    }
    return Container(
      color: const Color(0xFFEDE7FF),
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF6C4DF6),
          ),
        ),
      ),
    );
  }
}
