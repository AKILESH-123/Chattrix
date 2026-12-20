import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/providers/settings_provider.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  void _showSoundPicker(
    BuildContext context,
    WidgetRef ref,
    String currentSound,
  ) {
    final sounds = [
      'Default',
      'Chattrix Chime',
      'Gentle Melody',
      'Soft Pop',
      'Digital Bell',
      'None',
    ];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Notification Sound',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: sounds.map((s) {
            final isSelected = s == currentSound;
            return ListTile(
              title: Text(
                s,
                style: GoogleFonts.inter(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              trailing: isSelected
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF6C4DF6),
                    )
                  : null,
              onTap: () {
                Navigator.pop(ctx);
                ref
                    .read(settingsProvider.notifier)
                    .updateSingle('notification_sound', s);
              },
            );
          }).toList(),
        ),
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
          'Notifications',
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
          _buildHeader('Messages'),
          _buildSwitch(
            'Message Notifications',
            'Show notifications for new messages',
            settings?.notificationsMessages ?? true,
            (val) => ref
                .read(settingsProvider.notifier)
                .updateSingle('notifications_messages', val),
          ),
          _buildOptionTile(
            'Notification Sound',
            settings?.notificationSound ?? 'Default',
            Icons.music_note_rounded,
            onTap: () => _showSoundPicker(
              context,
              ref,
              settings?.notificationSound ?? 'Default',
            ),
          ),
          _buildSwitch(
            'Vibrate',
            'Vibrate on incoming messages',
            settings?.notificationVibrate ?? true,
            (val) => ref
                .read(settingsProvider.notifier)
                .updateSingle('notification_vibrate', val),
          ),

          const SizedBox(height: 24),
          _buildHeader('Calls'),
          _buildSwitch(
            'Call Notifications',
            'Show notifications for incoming voice and video calls',
            settings?.notificationsCalls ?? true,
            (val) => ref
                .read(settingsProvider.notifier)
                .updateSingle('notifications_calls', val),
          ),

          const SizedBox(height: 24),
          _buildHeader('Groups'),
          _buildSwitch(
            'Group Notifications',
            'Show notifications for group chats and mentions',
            settings?.notificationsGroups ?? true,
            (val) => ref
                .read(settingsProvider.notifier)
                .updateSingle('notifications_groups', val),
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

  Widget _buildOptionTile(
    String title,
    String value,
    IconData icon, {
    required VoidCallback onTap,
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
        leading: Icon(icon, color: const Color(0xFF6C4DF6), size: 22),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: GoogleFonts.inter(
                color: const Color(0xFF6C4DF6),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: Color(0xFF9CA3AF),
            ),
          ],
        ),
        onTap: onTap,
        ),
      ),
    );
  }
}
