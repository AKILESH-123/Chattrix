import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/constants/app_constants.dart';
import 'package:chattrix/core/models/user_model.dart';
import 'package:chattrix/features/auth/auth_provider.dart';

class CallsHeader extends ConsumerWidget {
  final VoidCallback onSearchTap;
  final VoidCallback onMoreTap;
  final VoidCallback onProfileTap;

  const CallsHeader({
    super.key,
    required this.onSearchTap,
    required this.onMoreTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authProvider).user;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF667085);
    final primaryColor = theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Brand Title & Tagline
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: TextSpan(
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                  children: [
                    TextSpan(
                      text: 'Chatt',
                      style: TextStyle(color: textMain),
                    ),
                    TextSpan(
                      text: 'rix',
                      style: TextStyle(color: primaryColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Connect. Chat. Stay Close.',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                ),
              ),
            ],
          ),

          // Right Icons: Search, More Options, Profile Avatar
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildIconButton(
                icon: Icons.search_rounded,
                tooltip: 'Search calls',
                color: textMain,
                onPressed: onSearchTap,
              ),
              _buildIconButton(
                icon: Icons.more_vert_rounded,
                tooltip: 'More options',
                color: textMain,
                onPressed: onMoreTap,
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onProfileTap,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? const Color(0xFF293244) : const Color(0xFFEDE7FF),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: _buildAvatarImage(currentUser),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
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
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return IconButton(
      icon: Icon(icon, color: color, size: 22),
      tooltip: tooltip,
      splashRadius: 20,
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
    );
  }

  Widget _buildAvatarImage(UserModel? user) {
    if (user?.profileImage != null && user!.profileImage!.isNotEmpty) {
      final imgUrl = user.profileImage!.startsWith('http')
          ? user.profileImage!
          : '${AppConstants.baseMediaUrl}${user.profileImage}';
      return Image.network(
        imgUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildFallbackAvatar(user),
      );
    }
    return _buildFallbackAvatar(user);
  }

  Widget _buildFallbackAvatar(UserModel? user) {
    return Container(
      color: const Color(0xFFEDE7FF),
      child: Center(
        child: Text(
          (user?.fullName != null && user!.fullName!.isNotEmpty)
              ? user.fullName![0].toUpperCase()
              : (user?.username != null && user!.username!.isNotEmpty)
                  ? user.username![0].toUpperCase()
                  : 'C',
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFF6C4DF6),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
