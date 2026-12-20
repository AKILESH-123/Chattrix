import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Help & Support',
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
          _buildHeader('Knowledge & FAQ'),
          _buildTile(
            'Frequently Asked Questions',
            'Read guides on privacy, calling, and chats',
            Icons.help_outline_rounded,
            onTap: () => _showFaqDialog(context),
          ),
          _buildTile(
            'Contact Support',
            'Chat directly with Chattrix support team',
            Icons.support_agent_rounded,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Connecting to Chattrix Support Desk...'),
                ),
              );
            },
          ),
          _buildTile(
            'Report a Problem',
            'Send logs and issue details to engineers',
            Icons.bug_report_outlined,
            onTap: () => _showReportDialog(context),
          ),

          const SizedBox(height: 24),
          _buildHeader('Policies & Guidelines'),
          _buildTile(
            'Privacy Help',
            'Learn how Chattrix protects end-to-end privacy',
            Icons.security_rounded,
            onTap: () => _showInfoDialog(
              context,
              'Privacy Help',
              'Chattrix utilizes industry-standard end-to-end encryption for 1-to-1 conversations and calls. Your private data is never shared with 3rd parties without explicit authorization.',
            ),
          ),
          _buildTile(
            'Terms Help',
            'Review user guidelines and community standards',
            Icons.description_outlined,
            onTap: () => _showInfoDialog(
              context,
              'Terms Help',
              'By using Chattrix, users agree to uphold respectful communication and comply with the platform terms of service.',
            ),
          ),
        ],
      ),
    );
  }

  void _showFaqDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Chattrix FAQs',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFaqItem(
                'How do I start a voice or video call?',
                'Navigate to the Calls or Chats tab, select a contact, and tap the call or video icon.',
              ),
              const SizedBox(height: 12),
              _buildFaqItem(
                'Are my messages private?',
                'Yes! Chattrix incorporates end-to-end encryption and strict visibility controls.',
              ),
              const SizedBox(height: 12),
              _buildFaqItem(
                'Can I use Chattrix across multiple devices?',
                'Yes, your active sessions can be managed and revoked anytime in Settings > Privacy & Security.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String q, String a) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          q,
          style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13.5),
        ),
        const SizedBox(height: 3),
        Text(
          a,
          style: GoogleFonts.inter(
            fontSize: 12.5,
            color: const Color(0xFF4B5563),
          ),
        ),
      ],
    );
  }

  void _showReportDialog(BuildContext context) {
    final reportCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Report a Problem',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: reportCtrl,
          decoration: const InputDecoration(
            hintText: 'Describe what happened or what error you encountered...',
          ),
          maxLines: 3,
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
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Thank you! Your feedback has been submitted to support.',
                  ),
                ),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Text(
          body,
          style: GoogleFonts.inter(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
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
