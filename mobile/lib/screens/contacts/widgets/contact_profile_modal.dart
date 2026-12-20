import 'package:flutter/material.dart';
import 'package:chattrix/core/models/contact_model.dart';

class ContactProfileModal extends StatelessWidget {
  final ContactModel contact;
  final VoidCallback onMessage;
  final VoidCallback onVoiceCall;
  final VoidCallback onVideoCall;
  final VoidCallback onRemove;
  final VoidCallback onBlock;

  const ContactProfileModal({
    super.key,
    required this.contact,
    required this.onMessage,
    required this.onVoiceCall,
    required this.onVideoCall,
    required this.onRemove,
    required this.onBlock,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Avatar with online status
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 46,
                  backgroundColor: const Color(0xFFC7B8F8),
                  backgroundImage: contact.profilePhoto != null &&
                          contact.profilePhoto!.isNotEmpty
                      ? NetworkImage(contact.profilePhoto!) as ImageProvider
                      : null,
                  child: (contact.profilePhoto == null ||
                          contact.profilePhoto!.isEmpty)
                      ? Text(
                          _getInitials(contact.fullName),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 32,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                Positioned(
                  bottom: 2,
                  right: 4,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: contact.isOnline
                          ? const Color(0xFF10B981)
                          : const Color(0xFF94A3B8),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Full Name
            Text(
              contact.fullName,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),

            // Username & status
            Text(
              '${contact.displayUsername} • ${contact.isOnline ? 'Online' : contact.lastSeenText}',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: contact.isOnline
                    ? const Color(0xFF10B981)
                    : const Color(0xFF6B7280),
                fontWeight: contact.isOnline ? FontWeight.w500 : FontWeight.normal,
              ),
            ),

            if (contact.email.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                contact.email,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: Color(0xFF9CA3AF),
                ),
              ),
            ],

            if (contact.bio != null && contact.bio!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F4FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  contact.bio!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: Color(0xFF4B3A8A),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),

            // Action Row: Message, Voice, Video
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionBtn(
                  icon: Icons.chat_bubble_rounded,
                  label: 'Message',
                  color: const Color(0xFF6C4DF6),
                  bgColor: const Color(0xFFEDE7FF),
                  onTap: () {
                    Navigator.pop(context);
                    onMessage();
                  },
                ),
                _buildActionBtn(
                  icon: Icons.call_rounded,
                  label: 'Voice',
                  color: const Color(0xFF6C4DF6),
                  bgColor: const Color(0xFFEDE7FF),
                  onTap: () {
                    Navigator.pop(context);
                    onVoiceCall();
                  },
                ),
                _buildActionBtn(
                  icon: Icons.videocam_rounded,
                  label: 'Video',
                  color: const Color(0xFF6C4DF6),
                  bgColor: const Color(0xFFEDE7FF),
                  onTap: () {
                    Navigator.pop(context);
                    onVideoCall();
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(color: Color(0xFFF3F4F6)),
            const SizedBox(height: 8),

            // Remove and Block
            ListTile(
              leading: const Icon(Icons.person_remove_outlined, color: Color(0xFFDC2626)),
              title: const Text(
                'Remove Contact',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFDC2626),
                ),
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.pop(context);
                onRemove();
              },
            ),
            ListTile(
              leading: const Icon(Icons.block_rounded, color: Color(0xFFDC2626)),
              title: const Text(
                'Block Contact',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFDC2626),
                ),
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.pop(context);
                onBlock();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        Material(
          color: bgColor,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Icon(icon, color: color, size: 24),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
