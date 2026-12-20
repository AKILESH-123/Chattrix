import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Large rounded search bar for Chats screen:
/// - Placeholder: "Search chats, contacts, messages..."
/// - Very light lavender background (#F7F4FF)
/// - Left search icon, right clear icon if active
class ChatSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback? onTap;
  final bool readOnly;

  const ChatSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final searchBg = isDark ? const Color(0xFF161616) : const Color(0xFFF7F4FF);
    final borderColor = isDark ? const Color(0xFF262626) : const Color(0xFFEDE7FF);
    final textMain = theme.colorScheme.onSurface;
    final hintColor = isDark ? const Color(0xFF8E929B) : const Color(0xFF9CA3AF);
    final iconColor = isDark ? const Color(0xFFD1D5DB) : const Color(0xFF7652F5);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: searchBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: borderColor,
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : const Color(0xFF7652F5))
                  .withValues(alpha: isDark ? 0.25 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.search_rounded,
              color: iconColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller,
                readOnly: readOnly,
                onTap: onTap,
                onChanged: onChanged,
                textAlignVertical: TextAlignVertical.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textMain,
                  height: 1.2,
                ),
                decoration: InputDecoration(
                  hintText: 'Search chats, contacts, messages...',
                  hintMaxLines: 1,
                  hintStyle: GoogleFonts.inter(
                    fontSize: 13.5,
                    color: hintColor,
                    fontWeight: FontWeight.w400,
                    height: 1.2,
                  ),
                  filled: false,
                  fillColor: Colors.transparent,
                  isCollapsed: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (controller.text.isNotEmpty)
              GestureDetector(
                onTap: onClear,
                child: const Padding(
                  padding: EdgeInsets.only(left: 6.0),
                  child: Icon(
                    Icons.cancel_rounded,
                    color: Color(0xFF9CA3AF),
                    size: 18,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
