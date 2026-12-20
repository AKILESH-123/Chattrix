import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:chattrix/core/constants/app_constants.dart';
import 'package:chattrix/core/models/call_model.dart';

class CallListItem extends StatelessWidget {
  final CallModel call;
  final VoidCallback onTap;
  final VoidCallback onVoiceCall;
  final VoidCallback onVideoCall;
  final VoidCallback onMoreOptions;
  final VoidCallback? onSwipeDelete;
  final VoidCallback? onSwipeCallBack;

  const CallListItem({
    super.key,
    required this.call,
    required this.onTap,
    required this.onVoiceCall,
    required this.onVideoCall,
    required this.onMoreOptions,
    this.onSwipeDelete,
    this.onSwipeCallBack,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF667085);
    final primaryColor = theme.colorScheme.primary;
    final callBtnBg = isDark ? const Color(0xFF171D2B) : const Color(0xFFF7F4FF);
    final callBtnBorder = isDark ? const Color(0xFF293244) : const Color(0xFFEDE7FF);

    return Dismissible(
      key: ValueKey('call-${call.id}'),
      direction: DismissDirection.horizontal,
      background: Container(
        color: const Color(0xFF10B981), // Swipe right: call back
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        child: const Icon(Icons.phone_forwarded_rounded, color: Colors.white, size: 24),
      ),
      secondaryBackground: Container(
        color: const Color(0xFFEF4444), // Swipe left: delete
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 24),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          onSwipeDelete?.call();
          return false;
        } else {
          onSwipeCallBack?.call();
          return false;
        }
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: primaryColor.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                // 1. Left: Profile Avatar with Online / Group indicator
                _buildAvatar(),

                const SizedBox(width: 14),

                // 2. Center: Name, Call Status with Arrow Icon, Time / Duration
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Contact Name
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              call.displayName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: textMain,
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (call.isGroupCall) ...[
                            const SizedBox(width: 4),
                            Icon(Icons.groups_rounded, size: 16, color: primaryColor),
                          ],
                        ],
                      ),

                      const SizedBox(height: 3),

                      // Status row (Arrow + Call status description)
                      Row(
                        children: [
                          _buildCallStatusIcon(),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              _getCallStatusLabel(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: _getCallStatusColor(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // 3. Right: Date/Time + Duration, Action Call Button, More Options
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Timestamp (e.g. 10:24 AM or Yesterday)
                    Text(
                      _formatDate(call.startedAt),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),

                    // Duration (e.g. 12:36 or — for missed)
                    Text(
                      call.isMissed ? '—' : _formatDuration(call.duration),
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 12),

                // 4. Voice / Video Call button
                GestureDetector(
                  onTap: call.isVideo ? onVideoCall : onVoiceCall,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: callBtnBg,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: callBtnBorder,
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        call.isVideo ? Icons.videocam_rounded : Icons.phone_rounded,
                        size: 19,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 4),

                // 5. More Options three dots
                IconButton(
                  icon: Icon(Icons.more_vert_rounded, size: 20, color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF)),
                  splashRadius: 18,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: onMoreOptions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFF3F4F6),
              width: 1.5,
            ),
          ),
          child: ClipOval(
            child: (call.displayImage != null && call.displayImage!.isNotEmpty)
                ? Image.network(
                    call.displayImage!.startsWith('http')
                        ? call.displayImage!
                        : '${AppConstants.baseMediaUrl}${call.displayImage}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => _buildFallbackAvatar(),
                  )
                : _buildFallbackAvatar(),
          ),
        ),

        // Online status dot
        if (!call.isGroupCall && call.isOnline)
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

        // Group mini badge
        if (call.isGroupCall)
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
              child: const Icon(Icons.groups_rounded, size: 10, color: Colors.white),
            ),
          ),
      ],
    );
  }

  Widget _buildFallbackAvatar() {
    final name = call.displayName;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'C';

    return Container(
      color: const Color(0xFFEDE7FF),
      child: Center(
        child: Text(
          initial,
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFF6C4DF6),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildCallStatusIcon() {
    if (call.isGroupCall) {
      return const Icon(Icons.group_rounded, size: 15, color: Color(0xFF6C4DF6));
    }
    if (call.isMissed) {
      return const Icon(Icons.call_missed_rounded, size: 15, color: Color(0xFFEF4444));
    }
    if (call.isOutgoing) {
      return const Icon(Icons.call_made_rounded, size: 15, color: Color(0xFF10B981));
    }
    return const Icon(Icons.call_received_rounded, size: 15, color: Color(0xFF3B82F6));
  }

  String _getCallStatusLabel() {
    if (call.isGroupCall) return 'Group Call';
    if (call.isMissed) return 'Missed Call';
    if (call.isOutgoing) return 'Outgoing Call';
    return 'Incoming Call';
  }

  Color _getCallStatusColor() {
    if (call.isGroupCall) return const Color(0xFF6C4DF6);
    if (call.isMissed) return const Color(0xFFEF4444);
    if (call.isOutgoing) return const Color(0xFF10B981);
    return const Color(0xFF3B82F6);
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final callDay = DateTime(dt.year, dt.month, dt.day);

    if (callDay == today) {
      return DateFormat('hh:mm a').format(dt);
    } else if (today.difference(callDay).inDays == 1) {
      return 'Yesterday';
    } else if (dt.year == now.year) {
      return DateFormat('d MMM, y').format(dt);
    } else {
      return DateFormat('d MMM, y').format(dt);
    }
  }

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '00:00';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
