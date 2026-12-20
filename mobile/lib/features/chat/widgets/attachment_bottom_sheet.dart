import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AttachmentType {
  document,
  camera,
  gallery,
  audio,
  location,
  contact,
}

class AttachmentBottomSheet extends StatelessWidget {
  final Function(AttachmentType) onSelect;

  const AttachmentBottomSheet({super.key, required this.onSelect});

  static Future<AttachmentType?> show(BuildContext context) {
    return showModalBottomSheet<AttachmentType>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => AttachmentBottomSheet(
        onSelect: (type) => Navigator.of(ctx).pop(type),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final sheetBg = isDark ? const Color(0xFF121827) : Colors.white;
    final textMain = isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
    final dividerColor = isDark ? const Color(0xFF293244) : const Color(0xFFE2E8F0);

    final items = [
      _AttachmentOption(
        type: AttachmentType.document,
        title: 'Document',
        icon: Icons.description_rounded,
        gradient: const [Color(0xFF6C4DF6), Color(0xFF8B5CF6)],
      ),
      _AttachmentOption(
        type: AttachmentType.camera,
        title: 'Camera',
        icon: Icons.camera_alt_rounded,
        gradient: const [Color(0xFFEC4899), Color(0xFFF43F5E)],
      ),
      _AttachmentOption(
        type: AttachmentType.gallery,
        title: 'Gallery',
        icon: Icons.photo_library_rounded,
        gradient: const [Color(0xFF8B5CF6), Color(0xFFA855F7)],
      ),
      _AttachmentOption(
        type: AttachmentType.audio,
        title: 'Audio',
        icon: Icons.headphones_rounded,
        gradient: const [Color(0xFFF59E0B), Color(0xFFD97706)],
      ),
      _AttachmentOption(
        type: AttachmentType.location,
        title: 'Location',
        icon: Icons.location_on_rounded,
        gradient: const [Color(0xFF10B981), Color(0xFF059669)],
      ),
      _AttachmentOption(
        type: AttachmentType.contact,
        title: 'Contact',
        icon: Icons.person_rounded,
        gradient: const [Color(0xFF0284C7), Color(0xFF2563EB)],
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.12),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.only(top: 10, bottom: 20, left: 20, right: 20),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 42,
                height: 4.5,
                decoration: BoxDecoration(
                  color: dividerColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 12),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Attach',
                  style: GoogleFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: textMain,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 3-column responsive grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 18,
                crossAxisSpacing: 18,
                childAspectRatio: 0.92,
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                return _buildOptionButton(context, item, isDark);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildOptionButton(BuildContext context, _AttachmentOption item, bool isDark) {
    return InkWell(
      onTap: () => onSelect(item.type),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Circular gradient icon
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: item.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: item.gradient.first.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Icon(item.icon, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AttachmentOption {
  final AttachmentType type;
  final String title;
  final IconData icon;
  final List<Color> gradient;

  _AttachmentOption({
    required this.type,
    required this.title,
    required this.icon,
    required this.gradient,
  });
}
