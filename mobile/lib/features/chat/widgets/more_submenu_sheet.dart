import 'package:flutter/material.dart';

enum MoreActionType {
  exportChat,
  clearChat,
  report,
  blockContact,
  addShortcut,
}

class MoreSubmenuSheet extends StatelessWidget {
  final bool isGroup;
  final bool isBlocked;
  final Function(MoreActionType action) onAction;

  const MoreSubmenuSheet({
    super.key,
    required this.isGroup,
    this.isBlocked = false,
    required this.onAction,
  });

  static Future<void> show(
    BuildContext context, {
    required bool isGroup,
    bool isBlocked = false,
    required Function(MoreActionType action) onAction,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MoreSubmenuSheet(
        isGroup: isGroup,
        isBlocked: isBlocked,
        onAction: (act) {
          Navigator.pop(ctx);
          onAction(act);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final textMain = theme.colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2433) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // Export Chat
            ListTile(
              leading: Icon(Icons.file_upload_outlined, color: primaryColor),
              title: Text('Export chat', style: TextStyle(color: textMain, fontSize: 15)),
              subtitle: const Text('Export conversation as a text file', style: TextStyle(fontSize: 12)),
              onTap: () => onAction(MoreActionType.exportChat),
            ),

            // Clear Chat
            ListTile(
              leading: const Icon(Icons.delete_sweep_outlined, color: Color(0xFFEF4444)),
              title: const Text('Clear chat', style: TextStyle(color: Color(0xFFEF4444), fontSize: 15)),
              subtitle: const Text('Delete messages in this chat for you', style: TextStyle(fontSize: 12)),
              onTap: () => onAction(MoreActionType.clearChat),
            ),

            // Report
            ListTile(
              leading: const Icon(Icons.flag_outlined, color: Color(0xFFF59E0B)),
              title: Text('Report', style: TextStyle(color: textMain, fontSize: 15)),
              subtitle: Text(
                'Report ${isGroup ? 'group' : 'contact'} for policy violations',
                style: const TextStyle(fontSize: 12),
              ),
              onTap: () => onAction(MoreActionType.report),
            ),

            // Block Contact (Direct chat only)
            if (!isGroup)
              ListTile(
                leading: Icon(
                  isBlocked ? Icons.check_circle_outline_rounded : Icons.block_rounded,
                  color: const Color(0xFFEF4444),
                ),
                title: Text(
                  isBlocked ? 'Unblock contact' : 'Block contact',
                  style: const TextStyle(color: Color(0xFFEF4444), fontSize: 15),
                ),
                subtitle: Text(
                  isBlocked ? 'Allow messages from this user' : 'Prevent messages and calls',
                  style: const TextStyle(fontSize: 12),
                ),
                onTap: () => onAction(MoreActionType.blockContact),
              ),

            // Add Shortcut
            ListTile(
              leading: Icon(Icons.add_to_home_screen_rounded, color: primaryColor),
              title: Text('Add chat shortcut', style: TextStyle(color: textMain, fontSize: 15)),
              subtitle: const Text('Add quick access to home screen', style: TextStyle(fontSize: 12)),
              onTap: () => onAction(MoreActionType.addShortcut),
            ),
          ],
        ),
      ),
    );
  }
}
