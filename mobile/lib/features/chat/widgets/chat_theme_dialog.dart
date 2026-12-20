import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/api_service.dart';

class ChatThemeDialog extends StatefulWidget {
  final int conversationId;
  final String currentTheme;
  final Function(String newTheme) onThemeChanged;

  const ChatThemeDialog({
    super.key,
    required this.conversationId,
    required this.currentTheme,
    required this.onThemeChanged,
  });

  static Future<void> show(
    BuildContext context, {
    required int conversationId,
    required String currentTheme,
    required Function(String newTheme) onThemeChanged,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => ChatThemeDialog(
        conversationId: conversationId,
        currentTheme: currentTheme,
        onThemeChanged: onThemeChanged,
      ),
    );
  }

  @override
  State<ChatThemeDialog> createState() => _ChatThemeDialogState();
}

class _ChatThemeDialogState extends State<ChatThemeDialog> {
  late String _selectedTheme;
  bool _isSaving = false;

  final List<Map<String, dynamic>> _themeOptions = [
    {
      'id': 'default',
      'title': 'Default Purple',
      'bgColor': Color(0xFFF1F5F9),
      'bubbleColor': Color(0xFF6C4DF6),
      'isDark': false,
    },
    {
      'id': 'light',
      'title': 'Light Pure',
      'bgColor': Color(0xFFFFFFFF),
      'bubbleColor': Color(0xFF7C3AED),
      'isDark': false,
    },
    {
      'id': 'dark',
      'title': 'Dark Slate',
      'bgColor': Color(0xFF0F172A),
      'bubbleColor': Color(0xFF6366F1),
      'isDark': true,
    },
    {
      'id': 'midnight',
      'title': 'Midnight Violet',
      'bgColor': Color(0xFF0B0F19),
      'bubbleColor': Color(0xFF4F35C9),
      'isDark': true,
    },
    {
      'id': 'doodle',
      'title': 'Pattern Wallpaper',
      'bgColor': Color(0xFFEDE9FE),
      'bubbleColor': Color(0xFF6366F1),
      'isDark': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedTheme = widget.currentTheme.isEmpty ? 'default' : widget.currentTheme;
  }

  Future<void> _handleApply() async {
    setState(() => _isSaving = true);
    try {
      final res = await ApiService().setChatTheme(widget.conversationId, _selectedTheme);
      if (res.data != null && res.data['success'] == true) {
        widget.onThemeChanged(_selectedTheme);
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save chat theme: $e')),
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
          Icon(Icons.palette_outlined, color: primaryColor, size: 24),
          const SizedBox(width: 10),
          Text(
            'Chat theme',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18, color: textMain),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customize the look and wallpaper for this conversation',
              style: TextStyle(fontSize: 13, color: textSecondary),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _themeOptions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final opt = _themeOptions[index];
                  final isSelected = _selectedTheme == opt['id'];

                  return GestureDetector(
                    onTap: () => setState(() => _selectedTheme = opt['id']),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 110,
                          decoration: BoxDecoration(
                            color: opt['bgColor'] as Color,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? primaryColor : (isDark ? const Color(0xFF2E384D) : const Color(0xFFCBD5E1)),
                              width: isSelected ? 3 : 1,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: primaryColor.withValues(alpha: 0.35),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    )
                                  ]
                                : null,
                          ),
                          child: Stack(
                            children: [
                              // Sample incoming bubble
                              Positioned(
                                top: 12,
                                left: 6,
                                child: Container(
                                  width: 44,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: (opt['isDark'] as bool) ? const Color(0xFF1E2433) : Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                              // Sample outgoing bubble
                              Positioned(
                                top: 38,
                                right: 6,
                                child: Container(
                                  width: 48,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: opt['bubbleColor'] as Color,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Positioned(
                                  bottom: 6,
                                  right: 6,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: primaryColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          opt['title'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? primaryColor : textMain,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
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
          onPressed: _isSaving ? null : _handleApply,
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
