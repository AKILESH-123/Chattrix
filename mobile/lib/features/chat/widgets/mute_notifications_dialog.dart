import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/api_service.dart';

class MuteNotificationsDialog extends StatefulWidget {
  final int conversationId;
  final bool currentMuted;
  final Function(bool isMuted) onMuteChanged;

  const MuteNotificationsDialog({
    super.key,
    required this.conversationId,
    required this.currentMuted,
    required this.onMuteChanged,
  });

  static Future<void> show(
    BuildContext context, {
    required int conversationId,
    required bool currentMuted,
    required Function(bool isMuted) onMuteChanged,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => MuteNotificationsDialog(
        conversationId: conversationId,
        currentMuted: currentMuted,
        onMuteChanged: onMuteChanged,
      ),
    );
  }

  @override
  State<MuteNotificationsDialog> createState() => _MuteNotificationsDialogState();
}

class _MuteNotificationsDialogState extends State<MuteNotificationsDialog> {
  String _selectedDuration = '8h'; // '8h', '1w', 'always'
  bool _isSaving = false;

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    try {
      final res = await ApiService().muteConversation(
        widget.conversationId,
        mute: true,
        duration: _selectedDuration,
      );
      if (res.data != null && res.data['success'] == true) {
        widget.onMuteChanged(true);
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to mute notifications: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleUnmute() async {
    setState(() => _isSaving = true);
    try {
      final res = await ApiService().muteConversation(
        widget.conversationId,
        mute: false,
      );
      if (res.data != null && res.data['success'] == true) {
        widget.onMuteChanged(false);
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to unmute: $e')),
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

    if (widget.currentMuted) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: theme.colorScheme.surface,
        title: Text(
          'Unmute notifications?',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18, color: textMain),
        ),
        content: const Text(
          'You will resume receiving notifications for messages in this conversation.',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _isSaving ? null : _handleUnmute,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text('Unmute', style: TextStyle(color: Colors.white)),
          ),
        ],
      );
    }

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: theme.colorScheme.surface,
      title: Text(
        'Mute notifications for...',
        style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18, color: textMain),
      ),
      contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RadioListTile<String>(
            title: const Text('8 hours'),
            value: '8h',
            groupValue: _selectedDuration,
            activeColor: primaryColor,
            onChanged: (val) => setState(() => _selectedDuration = val!),
          ),
          RadioListTile<String>(
            title: const Text('1 week'),
            value: '1w',
            groupValue: _selectedDuration,
            activeColor: primaryColor,
            onChanged: (val) => setState(() => _selectedDuration = val!),
          ),
          RadioListTile<String>(
            title: const Text('Always'),
            value: 'always',
            groupValue: _selectedDuration,
            activeColor: primaryColor,
            onChanged: (val) => setState(() => _selectedDuration = val!),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF64748B))),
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
              : const Text('OK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
