import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/providers/settings_provider.dart';
import 'package:chattrix/core/services/api_service.dart';
import 'package:chattrix/core/services/socket_service.dart';

class PrivacySecurityScreen extends ConsumerStatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  ConsumerState<PrivacySecurityScreen> createState() =>
      _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends ConsumerState<PrivacySecurityScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _sessions = [];
  List<dynamic> _blockedUsers = [];
  bool _loadingSessions = true;
  bool _loadingBlocked = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
    _loadBlocked();
  }

  Future<void> _loadSessions() async {
    try {
      final res = await _api.getSessions();
      if (res.data != null && res.data['success'] == true) {
        setState(() {
          _sessions = res.data['data']['sessions'] ?? [];
          _loadingSessions = false;
        });
      }
    } catch (_) {
      setState(() => _loadingSessions = false);
    }
  }

  Future<void> _loadBlocked() async {
    try {
      final res = await _api.getBlockedUsers();
      if (res.data != null && res.data['success'] == true) {
        setState(() {
          _blockedUsers = res.data['data']['blockedUsers'] ?? [];
          _loadingBlocked = false;
        });
      }
    } catch (_) {
      setState(() => _loadingBlocked = false);
    }
  }

  void _showVisibilityDialog({
    required String title,
    required String currentVal,
    required ValueChanged<String> onSelected,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRadioOption(
              'Everyone',
              'EVERYONE',
              currentVal,
              ctx,
              onSelected,
            ),
            _buildRadioOption(
              'My Contacts',
              'MY_CONTACTS',
              currentVal,
              ctx,
              onSelected,
            ),
            _buildRadioOption('Nobody', 'NOBODY', currentVal, ctx, onSelected),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioOption(
    String label,
    String value,
    String currentVal,
    BuildContext ctx,
    ValueChanged<String> onSelected,
  ) {
    final selected = currentVal == value;
    return ListTile(
      title: Text(
        label,
        style: GoogleFonts.inter(
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_circle_rounded, color: Color(0xFF6C4DF6))
          : null,
      onTap: () {
        Navigator.pop(ctx);
        onSelected(value);
      },
    );
  }

  String _formatVisibility(String val) {
    if (val == 'MY_CONTACTS') return 'My Contacts';
    if (val == 'NOBODY') return 'Nobody';
    return 'Everyone';
  }

  void _unblockUser(dynamic user) async {
    final id = user['id'] ?? user['blocked_user_id'];
    try {
      await _api.unblockUser(id);
      _loadBlocked();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unblocked ${user['full_name'] ?? user['username']}'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to unblock: $e')));
      }
    }
  }

  void _revokeSession(dynamic id) async {
    try {
      await _api.revokeSession(id);
      _loadSessions();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Session revoked.')));
      }
    } catch (_) {}
  }

  void _logoutAllDevices() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Log out from all devices?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'This will end active sessions on all other phones, computers, and web browsers.',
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
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await _api.logoutAll();
                _loadSessions();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('All other sessions revoked.'),
                    ),
                  );
                }
              } catch (_) {}
            },
            child: const Text('Log Out All'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);
    final settings = settingsAsync.value;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Privacy & Security',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.onSurface),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        children: [
          _buildSectionHeader('Who Can See My Info'),
          _buildOptionTile(
            'Last Seen',
            _formatVisibility(settings?.privacyLastSeen ?? 'EVERYONE'),
            Icons.access_time_rounded,
            onTap: () => _showVisibilityDialog(
              title: 'Who can see my last seen?',
              currentVal: settings?.privacyLastSeen ?? 'EVERYONE',
              onSelected: (val) => ref
                  .read(settingsProvider.notifier)
                  .updateSingle('privacy_last_seen', val),
            ),
          ),
          _buildOptionTile(
            'Online Status',
            _formatVisibility(settings?.privacyOnlineStatus ?? 'EVERYONE'),
            Icons.circle,
            iconColor: const Color(0xFF10B981),
            onTap: () => _showVisibilityDialog(
              title: 'Who can see when I am online?',
              currentVal: settings?.privacyOnlineStatus ?? 'EVERYONE',
              onSelected: (val) => ref
                  .read(settingsProvider.notifier)
                  .updateSingle('privacy_online_status', val),
            ),
          ),
          _buildOptionTile(
            'Profile Photo',
            _formatVisibility(settings?.privacyProfilePhoto ?? 'EVERYONE'),
            Icons.account_circle_outlined,
            onTap: () => _showVisibilityDialog(
              title: 'Who can see my profile photo?',
              currentVal: settings?.privacyProfilePhoto ?? 'EVERYONE',
              onSelected: (val) => ref
                  .read(settingsProvider.notifier)
                  .updateSingle('privacy_profile_photo', val),
            ),
          ),
          _buildOptionTile(
            'About (Bio)',
            _formatVisibility(settings?.privacyAbout ?? 'EVERYONE'),
            Icons.info_outline_rounded,
            onTap: () => _showVisibilityDialog(
              title: 'Who can see my About info?',
              currentVal: settings?.privacyAbout ?? 'EVERYONE',
              onSelected: (val) => ref
                  .read(settingsProvider.notifier)
                  .updateSingle('privacy_about', val),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader('Messaging Privacy'),
          _buildSwitchTile(
            'Read Receipts',
            'If turned off, you won\'t send or receive read receipts.',
            settings?.readReceipts ?? true,
            (val) => ref
                .read(settingsProvider.notifier)
                .updateSingle('read_receipts', val),
          ),
          _buildSwitchTile(
            'Typing Indicators',
            'Show when you are typing in chats.',
            settings?.typingIndicators ?? true,
            (val) {
              ref
                  .read(settingsProvider.notifier)
                  .updateSingle('typing_indicators', val);
              SocketService().setTypingVisibility(val);
            },
          ),

          const SizedBox(height: 24),
          _buildSectionHeader('Blocked Contacts (${_blockedUsers.length})'),
          if (_loadingBlocked)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(color: Color(0xFF6C4DF6)),
              ),
            )
          else if (_blockedUsers.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Text(
                'No blocked contacts.',
                style: GoogleFonts.inter(
                  color: const Color(0xFF9CA3AF),
                  fontSize: 13,
                ),
              ),
            )
          else
            ..._blockedUsers.map(
              (u) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF252B38)
                        : const Color(0xFFEDE7FF),
                    child: Icon(
                      Icons.block_rounded,
                      color: Color(0xFF6C4DF6),
                      size: 20,
                    ),
                  ),
                  title: Text(
                    u['full_name'] ?? u['username'] ?? 'User',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '@${u['username'] ?? ""}',
                    style: GoogleFonts.inter(fontSize: 12),
                  ),
                  trailing: TextButton(
                    onPressed: () => _unblockUser(u),
                    child: const Text(
                      'Unblock',
                      style: TextStyle(
                        color: Color(0xFF6C4DF6),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionHeader('Linked Devices & Sessions'),
              TextButton(
                onPressed: _logoutAllDevices,
                child: const Text(
                  'Log Out All',
                  style: TextStyle(
                    color: Color(0xFFEF4444),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          if (_loadingSessions)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(color: Color(0xFF6C4DF6)),
              ),
            )
          else if (_sessions.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Text(
                'Current device is the only active session.',
                style: GoogleFonts.inter(
                  color: const Color(0xFF9CA3AF),
                  fontSize: 13,
                ),
              ),
            )
          else
            ..._sessions.map((s) {
              final isRevoked = s['revoked_at'] != null;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: ListTile(
                  leading: Icon(
                    s['device_type']?.toString().contains('Web') == true
                        ? Icons.laptop_rounded
                        : Icons.phone_android_rounded,
                    color: isRevoked
                        ? const Color(0xFF9CA3AF)
                        : const Color(0xFF6C4DF6),
                  ),
                  title: Text(
                    s['device_name'] ?? 'Active Device',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      decoration: isRevoked ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text(
                    'IP: ${s['ip_address'] ?? "Unknown"} • ${isRevoked ? "Revoked" : "Active Now"}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isRevoked
                          ? const Color(0xFFEF4444)
                          : const Color(0xFF10B981),
                    ),
                  ),
                  trailing: isRevoked
                      ? null
                      : IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Color(0xFFEF4444),
                            size: 18,
                          ),
                          onPressed: () => _revokeSession(s['id']),
                        ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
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

  Widget _buildOptionTile(
    String title,
    String value,
    IconData icon, {
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: iconColor ?? const Color(0xFF6C4DF6),
          size: 22,
        ),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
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
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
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
            color: Theme.of(context).colorScheme.onSurface,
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
    );
  }
}
