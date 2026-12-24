import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import 'package:chattrix/core/services/api_service.dart';
import 'package:chattrix/features/auth/auth_provider.dart';
import 'package:chattrix/features/auth/login_screen.dart';
import 'package:chattrix/screens/calls/calls_screen.dart';
import 'package:chattrix/screens/chats/chats_screen.dart';
import 'package:chattrix/screens/chats/widgets/chattrix_bottom_nav.dart';
import 'package:chattrix/screens/contacts/contacts_screen.dart';
import 'package:chattrix/screens/splash/widgets/bottom_wave.dart';


import 'about_screen.dart';
import 'account_settings_screen.dart';
import 'appearance_settings_screen.dart';
import 'festival_animations_screen.dart';
import 'call_settings_screen.dart';
import 'chat_settings_screen.dart';
import 'contact_settings_screen.dart';
import 'help_support_screen.dart';
import 'notification_settings_screen.dart';
import 'privacy_security_screen.dart';
import 'storage_settings_screen.dart';
import 'widgets/logout_card.dart';
import 'widgets/profile_settings_card.dart';
import 'widgets/settings_banner.dart';
import 'widgets/settings_card_group.dart';
import 'widgets/settings_header.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  final bool isTabMode;

  const SettingsScreen({
    super.key,
    this.isTabMode = false,
  });

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final ApiService _api = ApiService();
  final ImagePicker _picker = ImagePicker();
  bool _isUploadingPhoto = false;
  bool _isRefreshing = false;

  Future<void> _refreshProfileData() async {
    if (_isRefreshing) return;
    _isRefreshing = true;

    try {
      await ref.read(authProvider.notifier).checkAuth();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to refresh profile. Please try again.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      _isRefreshing = false;
    }
  }

  void _showSearchSettingsDialog() {

    showSearch(
      context: context,
      delegate: _SettingsSearchDelegate(
        onNavigate: (widget) => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => widget),
        ),
      ),
    );
  }

  void _showMoreMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.help_outline_rounded, color: Color(0xFF6C4DF6)),
                title: Text('Help & Support', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline_rounded, color: Color(0xFF6C4DF6)),
                title: Text('About Chattrix', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.shield_outlined, color: Color(0xFF6C4DF6)),
                title: Text('Privacy & Security', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacySecurityScreen()));
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: Color(0xFFEF4444)),
                title: Text('Log Out', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFFEF4444))),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmLogout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Profile Photo',
                style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: Color(0xFF6C4DF6)),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndUploadImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: Color(0xFF6C4DF6)),
                title: const Text('Take Photo with Camera'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndUploadImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
                title: const Text('Remove Photo', style: TextStyle(color: Color(0xFFEF4444))),
                onTap: () {
                  Navigator.pop(ctx);
                  _removePhoto();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (file == null) return;

      setState(() => _isUploadingPhoto = true);
      final res = await _api.uploadAvatar(file.path);
      if (res.data != null && res.data['success'] == true) {
        await ref.read(authProvider.notifier).checkAuth();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile picture updated successfully!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload image: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _removePhoto() async {
    setState(() => _isUploadingPhoto = true);
    try {
      await _api.updateMe({'profileImage': null});
      await ref.read(authProvider.notifier).checkAuth();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo removed.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to remove photo: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Log out of Chattrix?',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: const Color(0xFF111827),
          ),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF4B5563)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFF6B7280))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authProvider.notifier).logout();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  void _handleBottomNavTap(int index) {
    if (index == 3) return; // Already on Settings
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ChatsScreen()),
      );
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const CallsScreen()),
      );
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ContactsScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    final group1 = [
      SettingsItem(
        icon: Icons.person_rounded,
        title: 'Account',
        subtitle: 'Manage your profile, email, and account settings',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountSettingsScreen())),
      ),
      SettingsItem(
        icon: Icons.shield_rounded,
        title: 'Privacy & Security',
        subtitle: 'Control your privacy, security and data',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacySecurityScreen())),
      ),
      SettingsItem(
        icon: Icons.notifications_rounded,
        title: 'Notifications',
        subtitle: 'Manage message, call and app notifications',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationSettingsScreen())),
      ),
      SettingsItem(
        icon: Icons.chat_bubble_rounded,
        title: 'Chats',
        subtitle: 'Chat settings, media, and backup',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatSettingsScreen())),
      ),
      SettingsItem(
        icon: Icons.phone_rounded,
        title: 'Calls',
        subtitle: 'Call settings, audio and video preferences',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CallSettingsScreen())),
      ),
      SettingsItem(
        icon: Icons.people_alt_rounded,
        title: 'Contacts',
        subtitle: 'Manage your contacts and blocked users',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactSettingsScreen())),
      ),
    ];

    final group2 = [
      SettingsItem(
        icon: Icons.palette_rounded,
        title: 'Appearance',
        subtitle: 'Theme, language and display settings',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppearanceSettingsScreen())),
      ),
      SettingsItem(
        icon: Icons.celebration_rounded,
        title: 'Festival Animations',
        subtitle: 'View automatic festival start & end dates (read-only)',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FestivalAnimationsScreen())),
      ),
      SettingsItem(
        icon: Icons.dns_rounded,
        title: 'Data & Storage',
        subtitle: 'Manage data usage and storage',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StorageSettingsScreen())),
      ),
      SettingsItem(
        icon: Icons.help_rounded,
        title: 'Help & Support',
        subtitle: 'Get help, contact support, and FAQs',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen())),
      ),
      SettingsItem(
        icon: Icons.info_rounded,
        title: 'About Chattrix',
        subtitle: 'App version, terms and policies',
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen())),
      ),
    ];

    final content = Stack(
      children: [
        // Decorative soft lavender waves behind content at the bottom
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 140,
          child: const BottomLavenderWaves(),
        ),

        // Scrollable content
        Column(
          children: [
            // Top Header
            if (!widget.isTabMode)
              SettingsHeader(
              onSearchTap: _showSearchSettingsDialog,
              onMoreTap: _showMoreMenu,
              onProfileTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AccountSettingsScreen()),
              ),
            ),

            // Scrollable settings list
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshProfileData,
                color: const Color(0xFF6C4DF6),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(bottom: widget.isTabMode ? 185 : 32),
                  children: [
                    // Title + Illustration
                    const SettingsBanner(),

                    const SizedBox(height: 8),

                    // Profile Card
                    ProfileSettingsCard(
                      user: user,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AccountSettingsScreen()),
                      ),
                      onCameraTap: _showPhotoOptions,
                    ),

                    const SizedBox(height: 6),

                    // Group 1: Account, Privacy, Notifications, Chats, Calls, Contacts
                    SettingsCardGroup(items: group1),

                    const SizedBox(height: 6),

                    // Group 2: Appearance, Data & Storage, Help & Support, About Chattrix
                    SettingsCardGroup(items: group2),

                    const SizedBox(height: 6),

                    // Log Out Card
                    LogoutCard(onTap: _confirmLogout),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),

        if (_isUploadingPhoto)
          Container(
            color: Colors.black.withValues(alpha: 0.3),
            child: const Center(
              child: CircularProgressIndicator(color: Color(0xFF6C4DF6)),
            ),
          ),
      ],
    );

    if (widget.isTabMode) {
      return content;
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: content,
      ),
      bottomNavigationBar: ChattrixBottomNav(
        currentIndex: 3,
        unreadChatsCount: 0,
        onTap: _handleBottomNavTap,
      ),
    );
  }
}

class _SettingsSearchDelegate extends SearchDelegate {
  final Function(Widget) onNavigate;

  _SettingsSearchDelegate({required this.onNavigate});

  final List<Map<String, dynamic>> _items = [
    {'title': 'Account', 'subtitle': 'Manage profile, email, and security', 'screen': const AccountSettingsScreen()},
    {'title': 'Privacy & Security', 'subtitle': 'Last seen, online status, read receipts', 'screen': const PrivacySecurityScreen()},
    {'title': 'Notifications', 'subtitle': 'Message and call tones, vibration', 'screen': const NotificationSettingsScreen()},
    {'title': 'Chats', 'subtitle': 'Enter sends, backup, wallpaper', 'screen': const ChatSettingsScreen()},
    {'title': 'Calls', 'subtitle': 'Ringtones, low data mode', 'screen': const CallSettingsScreen()},
    {'title': 'Contacts', 'subtitle': 'Sync, requests, add by email', 'screen': const ContactSettingsScreen()},
    {'title': 'Appearance', 'subtitle': 'Light, Dark, and System themes', 'screen': const AppearanceSettingsScreen()},
    {'title': 'Data & Storage', 'subtitle': 'Cache, storage usage, auto-download', 'screen': const StorageSettingsScreen()},
    {'title': 'Help & Support', 'subtitle': 'FAQs, report a problem', 'screen': const HelpSupportScreen()},
    {'title': 'About Chattrix', 'subtitle': 'Version, terms of service, licenses', 'screen': const AboutScreen()},
  ];

  @override
  List<Widget>? buildActions(BuildContext context) => [
        IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults(context);

  Widget _buildSearchResults(BuildContext context) {
    final results = _items.where((i) {
      final t = i['title'].toString().toLowerCase();
      final s = i['subtitle'].toString().toLowerCase();
      final q = query.toLowerCase().trim();
      return t.contains(q) || s.contains(q);
    }).toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (ctx, idx) {
        final item = results[idx];
        return ListTile(
          title: Text(item['title'], style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
          subtitle: Text(item['subtitle'], style: GoogleFonts.inter(fontSize: 12)),
          trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF9CA3AF)),
          onTap: () {
            close(context, null);
            onNavigate(item['screen'] as Widget);
          },
        );
      },
    );
  }
}
