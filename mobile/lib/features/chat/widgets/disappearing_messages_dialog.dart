import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/api_service.dart';

class DisappearingMessagesDialog extends StatefulWidget {
  final int conversationId;
  final String currentDuration; // 'off', '24h', '7d', '90d'
  final Function(String newDuration) onDurationChanged;

  const DisappearingMessagesDialog({
    super.key,
    required this.conversationId,
    required this.currentDuration,
    required this.onDurationChanged,
  });

  static Future<void> show(
    BuildContext context, {
    required int conversationId,
    required String currentDuration,
    required Function(String newDuration) onDurationChanged,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => DisappearingMessagesDialog(
        conversationId: conversationId,
        currentDuration: currentDuration,
        onDurationChanged: onDurationChanged,
      ),
    );
  }

  @override
  State<DisappearingMessagesDialog> createState() => _DisappearingMessagesDialogState();
}

class _DisappearingMessagesDialogState extends State<DisappearingMessagesDialog> {
  late String _selectedDuration;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedDuration = widget.currentDuration;
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    try {
      final res = await ApiService().setDisappearingMessages(
        widget.conversationId,
        _selectedDuration,
      );
      if (res.data != null && res.data['success'] == true) {
        widget.onDurationChanged(_selectedDuration);
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update timer: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF64748B);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: theme.colorScheme.surface,
      title: Row(
        children: [
          Icon(Icons.timer_outlined, color: primaryColor, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Disappearing messages',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18, color: textMain),
            ),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E2433) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'For more privacy, new messages will disappear from this chat after the selected duration. Note: Recipients can still save, screenshot, or forward them.',
                      style: TextStyle(fontSize: 12, color: textSecondary, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: const Text('24 hours'),
              value: '24h',
              groupValue: _selectedDuration,
              activeColor: primaryColor,
              onChanged: (val) => setState(() => _selectedDuration = val!),
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: const Text('7 days'),
              value: '7d',
              groupValue: _selectedDuration,
              activeColor: primaryColor,
              onChanged: (val) => setState(() => _selectedDuration = val!),
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: const Text('90 days'),
              value: '90d',
              groupValue: _selectedDuration,
              activeColor: primaryColor,
              onChanged: (val) => setState(() => _selectedDuration = val!),
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: const Text('Off'),
              value: 'off',
              groupValue: _selectedDuration,
              activeColor: primaryColor,
              onChanged: (val) => setState(() => _selectedDuration = val!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: textSecondary)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: _isSaving ? null : _handleSave,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : const Text('Apply', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
