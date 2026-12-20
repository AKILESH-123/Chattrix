import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/models/call_model.dart';

class CallActionSheet extends StatelessWidget {
  final CallModel call;
  final VoidCallback onCallBack;
  final VoidCallback onVideoCall;
  final VoidCallback onMessage;
  final VoidCallback onViewContact;
  final VoidCallback onDelete;
  final VoidCallback onBlock;

  const CallActionSheet({
    super.key,
    required this.call,
    required this.onCallBack,
    required this.onVideoCall,
    required this.onMessage,
    required this.onViewContact,
    required this.onDelete,
    required this.onBlock,
  });

  static void show(
    BuildContext context, {
    required CallModel call,
    required VoidCallback onCallBack,
    required VoidCallback onVideoCall,
    required VoidCallback onMessage,
    required VoidCallback onViewContact,
    required VoidCallback onDelete,
    required VoidCallback onBlock,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => CallActionSheet(
        call: call,
        onCallBack: () {
          Navigator.pop(ctx);
          onCallBack();
        },
        onVideoCall: () {
          Navigator.pop(ctx);
          onVideoCall();
        },
        onMessage: () {
          Navigator.pop(ctx);
          onMessage();
        },
        onViewContact: () {
          Navigator.pop(ctx);
          onViewContact();
        },
        onDelete: () {
          Navigator.pop(ctx);
          onDelete();
        },
        onBlock: () {
          Navigator.pop(ctx);
          onBlock();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFFEDE7FF),
                    child: Text(
                      call.displayName.isNotEmpty ? call.displayName[0].toUpperCase() : 'C',
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF6C4DF6),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          call.displayName,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          call.isGroupCall ? 'Group Call' : (call.isMissed ? 'Missed Call' : 'Recent Call'),
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFF667085),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 16, color: Color(0xFFF3F4F6)),

            _buildAction(
              icon: Icons.phone_rounded,
              title: 'Voice Call',
              color: Theme.of(context).colorScheme.onSurface,
              onTap: onCallBack,
            ),
            _buildAction(
              icon: Icons.videocam_rounded,
              title: 'Video Call',
              color: Theme.of(context).colorScheme.onSurface,
              onTap: onVideoCall,
            ),
            _buildAction(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'Message',
              color: Theme.of(context).colorScheme.onSurface,
              onTap: onMessage,
            ),
            _buildAction(
              icon: Icons.person_outline_rounded,
              title: 'View Info',
              color: Theme.of(context).colorScheme.onSurface,
              onTap: onViewContact,
            ),
            _buildAction(
              icon: Icons.delete_outline_rounded,
              title: 'Delete from call log',
              color: const Color(0xFFEF4444),
              onTap: onDelete,
            ),
            if (!call.isGroupCall)
              _buildAction(
                icon: Icons.block_flipped,
                title: 'Block Contact',
                color: const Color(0xFFEF4444),
                onTap: onBlock,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAction({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(
        title,
        style: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w500, color: color),
      ),
      onTap: onTap,
    );
  }
}
