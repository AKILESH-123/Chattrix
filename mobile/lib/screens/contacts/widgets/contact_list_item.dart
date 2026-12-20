import 'package:flutter/material.dart';
import 'package:chattrix/core/models/contact_model.dart';

class ContactListItem extends StatelessWidget {
  final ContactModel contact;
  final VoidCallback onMessage;
  final VoidCallback onVoiceCall;
  final VoidCallback onVideoCall;
  final VoidCallback onViewProfile;
  final VoidCallback onRemove;
  final VoidCallback onBlock;

  const ContactListItem({
    super.key,
    required this.contact,
    required this.onMessage,
    required this.onVoiceCall,
    required this.onVideoCall,
    required this.onViewProfile,
    required this.onRemove,
    required this.onBlock,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF6B7280);
    final primaryColor = theme.colorScheme.primary;
    final btnBg = isDark ? const Color(0xFF171D2B) : const Color(0xFFF1EDFF);

    return InkWell(
      onTap: onViewProfile,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          children: [
            // Circular Avatar with online indicator
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: isDark ? const Color(0xFF293244) : const Color(0xFFC7B8F8),
                  backgroundImage: contact.profilePhoto != null &&
                          contact.profilePhoto!.isNotEmpty
                      ? NetworkImage(contact.profilePhoto!) as ImageProvider
                      : null,
                  child: (contact.profilePhoto == null ||
                          contact.profilePhoto!.isEmpty)
                      ? Text(
                          _getInitials(contact.fullName),
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: contact.isOnline
                          ? const Color(0xFF10B981) // bright green
                          : const Color(0xFF94A3B8), // slate gray
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF121827) : Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),

            // Contact Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textMain,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          contact.displayUsername,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            color: textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '•',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? const Color(0xFF475569) : Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        contact.isOnline ? 'Online' : contact.lastSeenText,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: contact.isOnline
                              ? FontWeight.w500
                              : FontWeight.normal,
                          color: contact.isOnline
                              ? const Color(0xFF10B981)
                              : textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Action Buttons: Message, Voice Call, More
            _buildRoundIconButton(
              icon: Icons.chat_bubble_rounded,
              color: primaryColor,
              bgColor: btnBg,
              onTap: onMessage,
              tooltip: 'Message ${contact.fullName}',
            ),
            const SizedBox(width: 8),
            _buildRoundIconButton(
              icon: Icons.call_rounded,
              color: primaryColor,
              bgColor: btnBg,
              onTap: onVoiceCall,
              tooltip: 'Call ${contact.fullName}',
            ),
            const SizedBox(width: 4),

            // More Options Popup Menu
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                color: textSecondary,
                size: 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: theme.colorScheme.surface,
              elevation: 4,
              onSelected: (value) {
                switch (value) {
                  case 'profile':
                    onViewProfile();
                    break;
                  case 'video':
                    onVideoCall();
                    break;
                  case 'remove':
                    onRemove();
                    break;
                  case 'block':
                    onBlock();
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.person_outline_rounded, size: 18, color: textMain),
                      const SizedBox(width: 10),
                      Text('View Profile', style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: textMain)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'video',
                  child: Row(
                    children: [
                      Icon(Icons.videocam_outlined, size: 18, color: textMain),
                      const SizedBox(width: 10),
                      Text('Video Call', style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: textMain)),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'remove',
                  child: Row(
                    children: [
                      Icon(Icons.person_remove_outlined, size: 18, color: Color(0xFFDC2626)),
                      SizedBox(width: 10),
                      Text('Remove Contact', style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: Color(0xFFDC2626))),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'block',
                  child: Row(
                    children: [
                      Icon(Icons.block_rounded, size: 18, color: Color(0xFFDC2626)),
                      SizedBox(width: 10),
                      Text('Block Contact', style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: Color(0xFFDC2626))),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoundIconButton({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Semantics(
      label: tooltip,
      button: true,
      child: Material(
        color: bgColor,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              icon,
              size: 18,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
