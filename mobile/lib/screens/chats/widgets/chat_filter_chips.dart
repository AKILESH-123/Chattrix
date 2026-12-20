import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum ChatFilterType { all, unread, groups, favorites, archived }

/// Horizontal Filter Chips for Chats Screen:
/// - All, Unread, Groups, Favorites, Archived
/// - Selected: Solid purple background (#6C4DF6), white text
/// - Unselected: Soft lavender background (#EDE7FF), dark purple/gray text (#4F35C9)
class ChatFilterChips extends StatelessWidget {
  final ChatFilterType selectedFilter;
  final ValueChanged<ChatFilterType> onFilterChanged;
  final int unreadCount;

  const ChatFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final filters = [
      _FilterOption(type: ChatFilterType.all, label: 'All'),
      _FilterOption(type: ChatFilterType.unread, label: 'Unread', count: unreadCount),
      _FilterOption(type: ChatFilterType.groups, label: 'Groups'),
      _FilterOption(type: ChatFilterType.favorites, label: 'Favorites'),
      _FilterOption(type: ChatFilterType.archived, label: 'Archived'),
    ];

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    final unselectedBg = isDark ? const Color(0xFF171D2B) : const Color(0xFFEDE7FF);
    final unselectedText = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF4F35C9);

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = filters[index];
          final isSelected = option.type == selectedFilter;

          return GestureDetector(
            onTap: () => onFilterChanged(option.type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? primaryColor : unselectedBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? primaryColor
                      : (isDark ? const Color(0xFF293244) : Colors.transparent),
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: isDark ? 0.4 : 0.28),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      option.label,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? Colors.white : unselectedText,
                      ),
                    ),
                    if (option.count != null && option.count! > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : primaryColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${option.count}',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? primaryColor : Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FilterOption {
  final ChatFilterType type;
  final String label;
  final int? count;

  _FilterOption({
    required this.type,
    required this.label,
    this.count,
  });
}
