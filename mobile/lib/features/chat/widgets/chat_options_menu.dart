import 'package:flutter/material.dart';

enum ChatOverflowAction {
  newGroup,
  viewContact,
  search,
  mediaLinksDocs,
  muteNotifications,
  disappearingMessages,
  chatTheme,
  more,
  // Submenu options
  exportChat,
  clearChat,
  report,
  blockContact,
  addShortcut,
}

class ChatOptionsMenu extends StatelessWidget {
  final bool isGroup;
  final bool isMuted;
  final bool isBlocked;
  final Function(ChatOverflowAction) onSelected;

  const ChatOptionsMenu({
    super.key,
    required this.isGroup,
    this.isMuted = false,
    this.isBlocked = false,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final textMain = theme.colorScheme.onSurface;

    return Theme(
      data: theme.copyWith(
        popupMenuTheme: PopupMenuThemeData(
          color: isDark ? const Color(0xFF1E2433) : Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 12,
          shadowColor: Colors.black38,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isDark ? const Color(0xFF2E384D) : const Color(0xFFE2E8F0),
              width: 1,
            ),
          ),
          textStyle: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: textMain,
          ),
        ),
      ),
      child: PopupMenuButton<ChatOverflowAction>(
        icon: Icon(Icons.more_vert_rounded, color: textMain),
        tooltip: 'More options',
        offset: const Offset(0, 48),
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? const Color(0xFF2E384D) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        onSelected: onSelected,
        itemBuilder: (BuildContext context) => <PopupMenuEntry<ChatOverflowAction>>[
          _buildItem(
            value: ChatOverflowAction.newGroup,
            icon: Icons.group_add_rounded,
            title: 'New group',
            primaryColor: primaryColor,
            textMain: textMain,
          ),
          _buildItem(
            value: ChatOverflowAction.viewContact,
            icon: isGroup ? Icons.info_outline_rounded : Icons.person_outline_rounded,
            title: isGroup ? 'Group info' : 'View contact',
            primaryColor: primaryColor,
            textMain: textMain,
          ),
          _buildItem(
            value: ChatOverflowAction.search,
            icon: Icons.search_rounded,
            title: 'Search',
            primaryColor: primaryColor,
            textMain: textMain,
          ),
          _buildItem(
            value: ChatOverflowAction.mediaLinksDocs,
            icon: Icons.perm_media_outlined,
            title: 'Media, links, and docs',
            primaryColor: primaryColor,
            textMain: textMain,
          ),
          _buildItem(
            value: ChatOverflowAction.muteNotifications,
            icon: isMuted ? Icons.notifications_off_rounded : Icons.notifications_outlined,
            title: isMuted ? 'Unmute notifications' : 'Mute notifications',
            primaryColor: primaryColor,
            textMain: textMain,
          ),
          _buildItem(
            value: ChatOverflowAction.disappearingMessages,
            icon: Icons.timer_outlined,
            title: 'Disappearing messages',
            primaryColor: primaryColor,
            textMain: textMain,
          ),
          _buildItem(
            value: ChatOverflowAction.chatTheme,
            icon: Icons.palette_outlined,
            title: 'Chat theme',
            primaryColor: primaryColor,
            textMain: textMain,
          ),
          const PopupMenuDivider(height: 1),
          _buildItem(
            value: ChatOverflowAction.more,
            icon: Icons.more_horiz_rounded,
            title: 'More',
            primaryColor: primaryColor,
            textMain: textMain,
            trailingArrow: true,
          ),
        ],
      ),
    );
  }

  PopupMenuItem<ChatOverflowAction> _buildItem({
    required ChatOverflowAction value,
    required IconData icon,
    required String title,
    required Color primaryColor,
    required Color textMain,
    bool trailingArrow = false,
  }) {
    return PopupMenuItem<ChatOverflowAction>(
      value: value,
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(icon, size: 20, color: primaryColor),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: textMain,
              ),
            ),
          ),
          if (trailingArrow)
            Icon(Icons.chevron_right_rounded, size: 20, color: textMain.withValues(alpha: 0.5)),
        ],
      ),
    );
  }
}
