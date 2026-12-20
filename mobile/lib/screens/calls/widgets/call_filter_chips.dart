import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum CallFilterType {
  all,
  missed,
  incoming,
  outgoing,
}

class CallFilterChips extends StatelessWidget {
  final CallFilterType selectedFilter;
  final ValueChanged<CallFilterType> onFilterChanged;

  const CallFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final unselectedBg = isDark ? const Color(0xFF171D2B) : const Color(0xFFF7F4FF);
    final unselectedBorder = isDark ? const Color(0xFF293244) : const Color(0xFFEDE7FF);
    final unselectedText = theme.colorScheme.onSurface;

    final filters = [
      (type: CallFilterType.all, label: 'All'),
      (type: CallFilterType.missed, label: 'Missed'),
      (type: CallFilterType.incoming, label: 'Incoming'),
      (type: CallFilterType.outgoing, label: 'Outgoing'),
    ];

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
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? primaryColor : unselectedBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? primaryColor : unselectedBorder,
                  width: 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: isDark ? 0.4 : 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  option.label,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.white : unselectedText,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
