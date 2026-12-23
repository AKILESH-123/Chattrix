import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/models/message_model.dart';
import '../../core/constants/app_constants.dart';
import 'widgets/voice_message_player.dart';
import 'widgets/document_message_bubble.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final String? searchQuery;
  final Function(MessageModel)? onReply;
  final Function(MessageModel)? onEdit;
  final Function(MessageModel, String)? onReact;
  final Function(MessageModel)? onDelete;
  final VoidCallback? onCallBack;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.searchQuery,
    this.onReply,
    this.onEdit,
    this.onReact,
    this.onDelete,
    this.onCallBack,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF64748B);

    // Dark theme bubble colors:
    // Outgoing: Dark purple (e.g. #4F35C9 or #6C4DF6)
    // Incoming: Dark elevated surface (#1D2433 or #171D2B)
    final bubbleColor = isMe
        ? (isDark ? const Color(0xFF4F35C9) : const Color(0xFF6C4DF6))
        : (isDark ? const Color(0xFF1D2433) : Colors.white);

    final borderColor = isMe
        ? null
        : (isDark ? const Color(0xFF293244) : const Color(0xFFE2E8F0));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          child: GestureDetector(
            onTap: message.messageType == 'CALL' ? onCallBack : null,
            onLongPress: () => _showMessageOptions(context),
            child: Container(
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isMe ? 18 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 18),
                ),
                border: borderColor != null ? Border.all(color: borderColor) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Group sender name if received
                  if (!isMe)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        message.senderName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? const Color(0xFF9B82FF) : const Color(0xFF4F46E5),
                        ),
                      ),
                    ),

                  // Replied Message Quote
                  if (message.replyTo != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isMe
                            ? Colors.black.withValues(alpha: 0.15)
                            : (isDark ? const Color(0xFF171D2B) : const Color(0xFFF1F5F9)),
                        borderRadius: BorderRadius.circular(8),
                        border: Border(
                          left: BorderSide(
                            color: isMe ? Colors.white70 : primaryColor,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message.replyTo!.senderName,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isMe ? Colors.white70 : textSecondary,
                            ),
                          ),
                          Text(
                            message.replyTo!.text ?? message.replyTo!.type,
                            style: TextStyle(
                              fontSize: 12,
                              color: isMe ? Colors.white60 : textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                  // Message Content by Type
                  _buildContent(context, textMain, primaryColor, isDark),

                  const SizedBox(height: 4),

                  // Timestamp & Status checkmarks
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (message.isEdited)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Text(
                            'edited',
                            style: TextStyle(
                              fontSize: 10, 
                              fontStyle: FontStyle.italic, 
                              color: isMe ? Colors.white70 : const Color(0xFF94A3B8),
                            ),
                          ),
                        ),
                      Text(
                        DateFormat('hh:mm a').format(message.createdAt.toLocal()),
                        style: TextStyle(
                          fontSize: 10, 
                          color: isMe ? Colors.white70 : const Color(0xFF94A3B8),
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.status == 'READ' ? Icons.done_all_rounded :
                          message.status == 'DELIVERED' ? Icons.done_all_rounded :
                          message.status == 'SENT' ? Icons.done_rounded :
                          Icons.access_time_rounded,
                          size: 14,
                          color: message.status == 'READ' ? const Color(0xFF38BDF8) : Colors.white70,
                        ),
                      ],
                    ],
                  ),

                  // Reactions List
                  if (message.reactions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 4,
                        children: message.reactions.map((r) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isMe
                                ? Colors.black.withValues(alpha: 0.2)
                                : (isDark ? const Color(0xFF171D2B) : const Color(0xFFF1F5F9)),
                            borderRadius: BorderRadius.circular(10),
                            border: isMe
                                ? null
                                : Border.all(color: isDark ? const Color(0xFF293244) : const Color(0xFFE2E8F0)),
                          ),
                          child: Text(r.reaction, style: const TextStyle(fontSize: 12)),
                        )).toList(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Color textMain, Color primaryColor, bool isDark) {
    if (message.isDeleted) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.block_rounded, size: 14, color: isMe ? Colors.white70 : const Color(0xFF94A3B8)),
          const SizedBox(width: 4),
          Text(
            'This message was deleted',
            style: TextStyle(
              fontStyle: FontStyle.italic, 
              color: isMe ? Colors.white70 : const Color(0xFF94A3B8), 
              fontSize: 13,
            ),
          ),
        ],
      );
    }

    switch (message.messageType) {
      case 'IMAGE':
        final rawUrl = message.media?.url ?? '';
        final imgUrl = rawUrl.startsWith('http://') || rawUrl.startsWith('https://')
            ? rawUrl
            : '${AppConstants.baseMediaUrl}${rawUrl.startsWith('/') ? rawUrl : '/$rawUrl'}';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => Dialog(
                      backgroundColor: Colors.transparent,
                      insetPadding: EdgeInsets.zero,
                      child: Stack(
                        children: [
                          Center(
                            child: InteractiveViewer(
                              child: CachedNetworkImage(
                                imageUrl: imgUrl,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 40,
                            right: 20,
                            child: IconButton(
                              icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: CachedNetworkImage(
                  imageUrl: imgUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 180,
                    color: Colors.black12,
                    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                  errorWidget: (context, url, error) => const Icon(Icons.broken_image_rounded, color: Colors.grey, size: 40),
                ),
              ),
            ),
            if (message.messageText != null && message.messageText!.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                message.messageText!,
                style: TextStyle(
                  fontSize: 14.5,
                  color: isMe ? Colors.white : textMain,
                  height: 1.3,
                ),
              ),
            ],
          ],
        );

      case 'AUDIO':
        final rawUrl = message.media?.url ?? '';
        final audioUrl = rawUrl.startsWith('http://') || rawUrl.startsWith('https://')
            ? rawUrl
            : '${AppConstants.baseMediaUrl}${rawUrl.startsWith('/') ? rawUrl : '/$rawUrl'}';
        return VoiceMessagePlayer(
          audioUrl: audioUrl,
          durationSeconds: message.media?.duration,
          isMe: isMe,
        );

      case 'DOCUMENT':
        return DocumentMessageBubble(
          message: message,
          isMe: isMe,
        );

      case 'LOCATION':
        final lat = message.location?.latitude;
        final lng = message.location?.longitude;
        final locName = message.location?.name ?? 'Shared Location';
        return InkWell(
          onTap: () async {
            if (lat != null && lng != null) {
              final mapUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
              if (await canLaunchUrl(mapUri)) {
                await launchUrl(mapUri, mode: LaunchMode.externalApplication);
              }
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 220,
            decoration: BoxDecoration(
              color: isMe ? Colors.black.withValues(alpha: 0.15) : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: isMe ? Colors.white12 : const Color(0xFFE2E8F0),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.location_on_rounded, color: Color(0xFFEF4444), size: 32),
                        const SizedBox(height: 4),
                        Text(
                          '${lat?.toStringAsFixed(4)}, ${lng?.toStringAsFixed(4)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isMe ? Colors.white70 : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          locName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isMe ? Colors.white : textMain,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        'View →',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isMe ? Colors.white : primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

      case 'CONTACT':
        final cName = message.contact?.name ?? 'Contact';
        final cPhone = message.contact?.phone ?? '';
        return Container(
          width: 200,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isMe ? Colors.black.withValues(alpha: 0.15) : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: isMe ? Colors.white24 : const Color(0xFFEDE7FF),
                child: Icon(Icons.person_rounded, color: isMe ? Colors.white : primaryColor, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      cName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isMe ? Colors.white : textMain,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (cPhone.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        cPhone,
                        style: TextStyle(
                          fontSize: 12,
                          color: isMe ? Colors.white70 : const Color(0xFF64748B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );

      case 'CALL':
        final isVideo = (message.messageText ?? '').toLowerCase().contains('video');
        final isMissed = (message.messageText ?? '').toLowerCase().contains('missed') ||
            (message.messageText ?? '').toLowerCase().contains('declined');
        final callIcon = isVideo
            ? (isMissed ? Icons.missed_video_call_rounded : Icons.videocam_rounded)
            : (isMissed ? Icons.phone_missed_rounded : Icons.phone_rounded);
        final iconColor = isMissed
            ? const Color(0xFFEF4444)
            : (isMe ? Colors.white : const Color(0xFF7C3AED));

        return Container(
          constraints: const BoxConstraints(minWidth: 160),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isMissed
                      ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                      : (isMe ? Colors.white24 : const Color(0xFFF3E8FF)),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  callIcon,
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message.messageText ?? (isVideo ? 'Video call' : 'Audio call'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isMe
                            ? Colors.white
                            : (isMissed ? const Color(0xFFEF4444) : textMain),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isMissed ? 'Tap to call back' : (isMe ? 'Outgoing' : 'Incoming'),
                      style: TextStyle(
                        fontSize: 11,
                        color: isMe ? Colors.white70 : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

      default:
        return _buildHighlightedText(
          message.messageText ?? '',
          isMe ? Colors.white : textMain,
        );
    }
  }

  Widget _buildHighlightedText(String text, Color baseColor) {
    if (searchQuery == null || searchQuery!.trim().isEmpty || !text.toLowerCase().contains(searchQuery!.toLowerCase())) {
      return Text(
        text,
        style: TextStyle(
          fontSize: 15,
          color: baseColor,
          height: 1.3,
        ),
      );
    }

    final query = searchQuery!.toLowerCase();
    final lower = text.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final index = lower.indexOf(query, start);
      if (index == -1) {
        if (start < text.length) {
          spans.add(TextSpan(text: text.substring(start)));
        }
        break;
      }

      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }

      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: const TextStyle(
            backgroundColor: Color(0xFFFBBF24), // amber/yellow highlight
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
          ),
        ),
      );

      start = index + query.length;
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(fontSize: 15, color: baseColor, height: 1.3),
        children: spans,
      ),
    );
  }

  void _showMessageOptions(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textMain = theme.colorScheme.onSurface;
    final dividerColor = isDark ? const Color(0xFF293244) : const Color(0xFFE2E8F0);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Quick emoji reactions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: ['❤️', '👍', '😂', '😮', '😢', '🙏'].map((emoji) {
                    return InkWell(
                      onTap: () {
                        Navigator.pop(ctx);
                        onReact?.call(message, emoji);
                      },
                      child: Text(emoji, style: const TextStyle(fontSize: 26)),
                    );
                  }).toList(),
                ),
                Divider(color: dividerColor, height: 24),
                ListTile(
                  leading: Icon(Icons.reply_rounded, color: textMain),
                  title: Text('Reply', style: TextStyle(color: textMain)),
                  onTap: () {
                    Navigator.pop(ctx);
                    onReply?.call(message);
                  },
                ),
                if (isMe && message.messageType == 'TEXT' && !message.isDeleted)
                  ListTile(
                    leading: Icon(Icons.edit_rounded, color: textMain),
                    title: Text('Edit Message', style: TextStyle(color: textMain)),
                    onTap: () {
                      Navigator.pop(ctx);
                      onEdit?.call(message);
                    },
                  ),
                if (isMe && !message.isDeleted)
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
                    title: const Text('Delete for Everyone', style: TextStyle(color: Color(0xFFEF4444))),
                    onTap: () {
                      Navigator.pop(ctx);
                      onDelete?.call(message);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
