import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/services/api_service.dart';
import 'package:chattrix/screens/contacts/contacts_screen.dart';
import 'package:chattrix/screens/contacts/widgets/friend_request_success_dialog.dart';
import 'package:dio/dio.dart';

class ContactSettingsScreen extends StatefulWidget {
  const ContactSettingsScreen({super.key});

  @override
  State<ContactSettingsScreen> createState() => _ContactSettingsScreenState();
}

class _ContactSettingsScreenState extends State<ContactSettingsScreen> {
  bool _syncContacts = true;
  final ApiService _api = ApiService();

  void _showAddByEmailDialog() {
    final emailCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Add Contact by Email',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'User Email Address',
            hintText: 'alex@example.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C4DF6),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final email = emailCtrl.text.trim();
              if (email.isEmpty) return;
              Navigator.pop(ctx);
              try {
                final res = await _api.addContactByEmail(email);
                if (!mounted) return;
                if (res.data != null && res.data['success'] == true) {
                  showFriendRequestSuccessDialog(
                    context: context,
                    buttonText: 'Go to Contacts',
                    onOkay: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ContactsScreen()),
                      );
                    },
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(res.data?['message'] ?? 'Could not add contact'),
                      backgroundColor: const Color(0xFFDC2626),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  String msg = 'Failed to send request.';
                  if (e is DioException && e.response?.data is Map) {
                    msg = e.response?.data['message'] ?? msg;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(msg),
                      backgroundColor: const Color(0xFFDC2626),
                    ),
                  );
                }
              }
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Contacts',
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
          _buildHeader('Manage Connections'),
          _buildTile(
            'All Contacts',
            'View and manage your current contacts',
            Icons.people_alt_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactsScreen()),
              );
            },
          ),
          _buildTile(
            'Add Contact by Email',
            'Send an invitation to connect on Chattrix',
            Icons.person_add_alt_1_rounded,
            onTap: _showAddByEmailDialog,
          ),

          const SizedBox(height: 24),
          _buildHeader('Sync & Privacy'),
          _buildSwitch(
            'Contact Sync',
            'Periodically synchronize contacts with device address book',
            _syncContacts,
            (val) => setState(() => _syncContacts = val),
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
      ),
    );
  }

  Widget _buildTile(
    String title,
    String subtitle,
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
