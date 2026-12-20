import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/providers/settings_provider.dart';
import 'package:chattrix/core/theme/theme_provider.dart';

class AppearanceSettingsScreen extends ConsumerWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentThemeMode = ref.watch(themeModeProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = theme.scaffoldBackgroundColor;
    final surfaceColor = theme.colorScheme.surface;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF6B7280);
    final borderColor = isDark ? const Color(0xFF293244) : const Color(0xFFF1F1F5);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          'Appearance',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: textMain,
          ),
        ),
        backgroundColor: surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: textMain),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        children: [
          _buildHeader('Theme', textSecondary),
          _buildThemeCard(
            context,
            ref,
            title: 'Light Theme (Default)',
            subtitle: 'Clean, bright lavender and purple aesthetics',
            icon: Icons.light_mode_rounded,
            mode: ThemeMode.light,
            isSelected: currentThemeMode == ThemeMode.light,
            isDark: isDark,
          ),
          _buildThemeCard(
            context,
            ref,
            title: 'Dark Theme',
            subtitle: 'Sleek dark background with purple accents',
            icon: Icons.dark_mode_rounded,
            mode: ThemeMode.dark,
            isSelected: currentThemeMode == ThemeMode.dark,
            isDark: isDark,
          ),
          _buildThemeCard(
            context,
            ref,
            title: 'System Default',
            subtitle: 'Follow your device system display settings',
            icon: Icons.settings_brightness_rounded,
            mode: ThemeMode.system,
            isSelected: currentThemeMode == ThemeMode.system,
            isDark: isDark,
          ),

          const SizedBox(height: 24),
          _buildHeader('Language', textSecondary),
          Container(
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(
                  Icons.language_rounded,
                  color: Color(0xFF6C4DF6),
                  size: 22,
                ),
                title: Text(
                  'App Language',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textMain,
                  ),
                ),
                subtitle: Text(
                  'English (US)',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: textSecondary,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? const Color(0xFF64748B) : const Color(0xFF9CA3AF),
                  size: 20,
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('English is currently active.')),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildThemeCard(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String subtitle,
    required IconData icon,
    required ThemeMode mode,
    required bool isSelected,
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF667085);

    // Selected styling:
    // Purple border, very light purple background
    // Unselected styling:
    // Normal border, surface in light / dark
    final cardBg = isSelected
        ? (isDark ? const Color(0xFF1E1B4B) : const Color(0xFFF7F4FF))
        : theme.colorScheme.surface;

    final borderSide = isSelected
        ? BorderSide(color: primaryColor, width: 1.8)
        : BorderSide(
            color: isDark ? const Color(0xFF293244) : const Color(0xFFF1F1F5),
            width: 1.0,
          );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderSide.color,
          width: borderSide.width,
        ),
        boxShadow: [
          if (isSelected)
            BoxShadow(
              color: primaryColor.withValues(alpha: isDark ? 0.25 : 0.08),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(
            icon,
            color: isSelected ? primaryColor : (isDark ? const Color(0xFFA7B0C0) : const Color(0xFF6B7280)),
            size: 24,
          ),
          title: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: textMain,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: textSecondary,
            ),
          ),
          trailing: isSelected
              ? Icon(
                  Icons.check_circle_rounded,
                  color: primaryColor,
                  size: 22,
                )
              : Icon(
                  Icons.radio_button_unchecked_rounded,
                  color: isDark ? const Color(0xFF475569) : const Color(0xFFD1D5DB),
                  size: 22,
                ),
          onTap: () async {
            await ref.read(themeModeProvider.notifier).setThemeMode(mode);
            String strMode = 'LIGHT';
            if (mode == ThemeMode.dark) strMode = 'DARK';
            if (mode == ThemeMode.system) strMode = 'SYSTEM';
            ref
                .read(settingsProvider.notifier)
                .updateSingle('theme_mode', strMode);
          },
        ),
      ),
    );
  }
}
