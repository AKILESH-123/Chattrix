import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ContactRequestItem extends StatelessWidget {
  final Map<String, dynamic> request;
  final bool isIncoming;
  final bool isProcessing;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback? onCancel;

  const ContactRequestItem({
    super.key,
    required this.request,
    required this.isIncoming,
    this.isProcessing = false,
    required this.onAccept,
    required this.onReject,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final senderMap = request['sender'] as Map<String, dynamic>?;
    final receiverMap = request['receiver'] as Map<String, dynamic>?;
    final userMap = isIncoming ? (senderMap ?? receiverMap) : (receiverMap ?? senderMap);

    final fullName = ((userMap?['fullName'] ??
                userMap?['full_name'] ??
                request['full_name'] ??
                request['fullName']) as String?)
            ?.trim() ??
        '';
    final username =
        ((userMap?['username'] ?? request['username']) as String?)?.trim() ?? '';
    final email =
        ((userMap?['email'] ?? request['email']) as String?)?.trim() ?? '';
    final profileImage = (userMap?['profileImage'] ??
        userMap?['profile_image'] ??
        request['profile_image'] ??
        request['profileImage']) as String?;

    final displayName = fullName.isNotEmpty
        ? fullName
        : username.isNotEmpty
            ? username
            : email.isNotEmpty
                ? email
                : 'Unknown User';

    final displaySub = email.isNotEmpty
        ? email
        : username.isNotEmpty
            ? '@$username'
            : '';

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF171C2B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF262D42) : const Color(0xFFEDE7FF);
    final primaryPurple = isDark ? const Color(0xFF8057FF) : const Color(0xFF7047F5);
    final textMain = isDark ? Colors.white : const Color(0xFF202033);
    final textSecondary = isDark ? const Color(0xFFA8AEC0) : const Color(0xFF77778A);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : primaryPurple)
                .withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Circular Avatar
          CircleAvatar(
            radius: 23,
            backgroundColor: const Color(0xFFC7B8F8),
            backgroundImage: (profileImage != null && profileImage.isNotEmpty)
                ? NetworkImage(profileImage)
                : null,
            child: (profileImage == null || profileImage.isEmpty)
                ? Text(
                    _getInitials(displayName),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),

          // Name + email
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: textMain,
                  ),
                ),
                if (displaySub.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    displaySub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Right side actions matching reference screenshot
          if (isIncoming)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 34,
                  child: ElevatedButton(
                    onPressed: isProcessing ? null : onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: isProcessing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Accept',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  height: 34,
                  child: TextButton(
                    onPressed: isProcessing ? null : onReject,
                    style: TextButton.styleFrom(
                      backgroundColor: isDark
                          ? const Color(0xFF20263A)
                          : const Color(0xFFF0EBFF),
                      foregroundColor: textMain,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      'Decline',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF251E47)
                        : const Color(0xFFF0EBFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: primaryPurple,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Pending',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: primaryPurple,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: isProcessing ? null : (onCancel ?? onReject),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: Color(0xFFEF4444),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Cancel Request',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed[0].toUpperCase();
  }
}
