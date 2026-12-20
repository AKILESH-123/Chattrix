import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/providers/settings_provider.dart';

class ChatSettingsScreen extends ConsumerWidget {
  const ChatSettingsScreen({super.key});

  void _confirmClearAllChats(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Clear all chats?',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: const Color(0xFFEF4444),
          ),
        ),
        content: const Text(
          'Messages inside all conversations will be cleared.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chat messages cleared.')),
              );
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void _showBackupDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Chat Backup',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last Backup: Today, 04:30 AM',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Total Size: 4.8 MB',
              style: GoogleFonts.inter(color: const Color(0xFF6B7280)),
            ),
            const SizedBox(height: 12),
            Text(
              'Backup frequency is set to Daily. Chattrix end-to-end encrypted backup is enabled.',
              style: GoogleFonts.inter(fontSize: 12.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C4DF6),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Backup complete! 4.8 MB uploaded.'),
                ),
              );
            },
            child: const Text('Back Up Now'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final settings = settingsAsync.value;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Chats',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.onSurface),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        children: [
          _buildHeader('Chat Display & Typing'),
          _buildSwitch(
            'Enter is Send',
            'Enter key on keyboard will send your message',
            settings?.enterIsSend ?? false,
            (val) => ref
                .read(settingsProvider.notifier)
                .updateSingle('enter_is_send', val),
          ),
          _buildTile(
            'Chat Wallpaper',
            'Default subtle pattern',
            Icons.wallpaper_rounded,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Chat wallpaper set to modern light theme.'),
                ),
              );
            },
          ),
          _buildTile(
            'Font Size',
            'Medium (Default)',
            Icons.format_size_rounded,
            onTap: () {},
          ),

          const SizedBox(height: 24),
          _buildHeader('Media Auto-Download'),
          _buildSwitch(
            'When using Wi-Fi',
            'Automatically download photos and audio on Wi-Fi',
            settings?.mediaAutoDownloadWifi ?? true,
            (val) => ref
                .read(settingsProvider.notifier)
                .updateSingle('media_auto_download_wifi', val),
          ),
          _buildSwitch(
            'When using Mobile Data',
            'Automatically download photos on cellular data',
            settings?.mediaAutoDownloadCellular ?? false,
            (val) => ref
                .read(settingsProvider.notifier)
                .updateSingle('media_auto_download_cellular', val),
          ),

          const SizedBox(height: 24),
          _buildHeader('Chat History & Backup'),
          _buildTile(
            'Chat Backup',
            'Daily backup • 4.8 MB',
            Icons.cloud_upload_outlined,
            onTap: () => _showBackupDialog(context),
          ),
          _buildTile(
            'Clear All Chats',
            'Delete messages from your device',
            Icons.delete_sweep_outlined,
            color: const Color(0xFFEF4444),
            onTap: () => _confirmClearAllChats(context),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF6B7280),
        ),
      ),
    );
  }

  Widget _buildSwitch(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Builder(
      builder: (context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: SwitchListTile(
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: const Color(0xFF6B7280),
          ),
        ),
        value: value,
        activeThumbColor: const Color(0xFF6C4DF6),
        onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildTile(
    String title,
    String subtitle,
    IconData icon, {
    required VoidCallback onTap,
    Color? color,
  }) {
    return Builder(
      builder: (context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: ListTile(
        leading: Icon(icon, color: color ?? const Color(0xFF6C4DF6), size: 22),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: color ?? const Color(0xFF111827),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: const Color(0xFF6B7280),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          size: 20,
          color: Color(0xFF9CA3AF),
        ),
        onTap: onTap,
        ),
      ),
    );
  }
}
