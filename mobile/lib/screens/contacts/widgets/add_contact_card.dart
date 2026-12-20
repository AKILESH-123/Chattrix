import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AddContactCard extends StatefulWidget {
  final Future<dynamic> Function(String email)? onAddContact;
  final TextEditingController? controller;
  final bool isLoading;
  final VoidCallback? onAdd;

  const AddContactCard({
    super.key,
    this.onAddContact,
    this.controller,
    this.isLoading = false,
    this.onAdd,
  });

  @override
  State<AddContactCard> createState() => _AddContactCardState();
}

class _AddContactCardState extends State<AddContactCard> {
  late TextEditingController _textController;
  bool _isInternalLoading = false;

  @override
  void initState() {
    super.initState();
    _textController = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _textController.dispose();
    }
    super.dispose();
  }

  Future<void> _triggerAdd() async {
    if (widget.isLoading || _isInternalLoading) return;

    final email = _textController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an email address'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$');
    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address'),
          backgroundColor: Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    if (widget.onAddContact != null) {
      setState(() => _isInternalLoading = true);
      try {
        final result = await widget.onAddContact!(email);
        if (result == true) {
          _textController.clear();
        }
      } finally {
        if (mounted) {
          setState(() => _isInternalLoading = false);
        }
      }
    } else if (widget.onAdd != null) {
      widget.onAdd!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool loading = widget.isLoading || _isInternalLoading;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryPurple = isDark ? const Color(0xFF8057FF) : const Color(0xFF7047F5);
    final secondaryPurple = const Color(0xFF8B5CF6);
    final textMain = isDark ? Colors.white : const Color(0xFF202033);
    final textSecondary = isDark ? const Color(0xFFA8AEC0) : const Color(0xFF77778A);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF171C2B), Color(0xFF201A3B)]
              : const [Color(0xFFF3EEFF), Color(0xFFF9F7FF)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF2C264A) : const Color(0xFFE7DEFF),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : primaryPurple)
                .withValues(alpha: isDark ? 0.3 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Circular purple mail icon + Heading + Subtitle
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryPurple, secondaryPurple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primaryPurple.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.mark_email_unread_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Contact by Email',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: textMain,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Connect with people on Chattrix',
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Full-width rounded email input
          SizedBox(
            height: 48,
            child: TextField(
              controller: _textController,
              keyboardType: TextInputType.emailAddress,
              cursorColor: primaryPurple,
              textAlignVertical: TextAlignVertical.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: textMain,
              ),
              decoration: InputDecoration(
                hintText: 'Enter email address',
                hintStyle: GoogleFonts.inter(
                  fontSize: 14,
                  color: isDark ? const Color(0xFF8E95A9) : const Color(0xFF9494A8),
                ),
                prefixIcon: Icon(
                  Icons.mail_rounded,
                  color: primaryPurple,
                  size: 20,
                ),
                filled: true,
                fillColor: isDark ? const Color(0xFF101522) : Colors.white,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(
                    color: isDark ? const Color(0xFF2B3247) : const Color(0xFFEDE7FF),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(
                    color: isDark ? const Color(0xFF2B3247) : const Color(0xFFEDE7FF),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: primaryPurple, width: 1.5),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Full-width purple gradient Add Contact button
          Container(
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryPurple, secondaryPurple],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: primaryPurple.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: loading ? null : _triggerAdd,
                child: Center(
                  child: loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.person_add_alt_1_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Add Contact',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
