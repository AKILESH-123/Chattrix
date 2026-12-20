import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/models/conversation_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/api_service.dart';
import 'media_links_docs_screen.dart';

class ViewContactScreen extends StatefulWidget {
  final ConversationModel conversation;
  final bool isGroup;
  final VoidCallback? onSearchTap;
  final VoidCallback? onMuteTap;
  final VoidCallback? onClearChatTap;

  const ViewContactScreen({
    super.key,
    required this.conversation,
    required this.isGroup,
    this.onSearchTap,
    this.onMuteTap,
    this.onClearChatTap,
  });

  @override
  State<ViewContactScreen> createState() => _ViewContactScreenState();
}

class _ViewContactScreenState extends State<ViewContactScreen> {
  bool _isBlocked = false;
  bool _isLoadingBlock = false;
  Map<String, dynamic>? _contactDetails;

  @override
  void initState() {
    super.initState();
    _checkBlockStatus();
    _fetchDetails();
  }

  Future<void> _checkBlockStatus() async {
    if (widget.isGroup || widget.conversation.directUser == null) return;
    try {
      final res = await ApiService().getBlockedUsers();
      if (res.data != null && res.data['success'] == true) {
        final List blocked = res.data['data']?['blockedUsers'] ?? [];
        final targetId = widget.conversation.directUser!.id;
        final isBlk = blocked.any((b) => b['blocked_user_id'] == targetId || b['id'] == targetId);
        if (mounted) setState(() => _isBlocked = isBlk);
      }
    } catch (_) {}
  }

  Future<void> _fetchDetails() async {
    try {
      final res = await ApiService().getConversationById(widget.conversation.id);
      if (res.data != null && res.data['success'] == true) {
        if (mounted) {
          setState(() {
            _contactDetails = res.data['data']?['conversation'];
          });
        }
      }
    } catch (_) {}
  }

  String _resolveAvatar(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final base = AppConstants.baseMediaUrl.endsWith('/')
        ? AppConstants.baseMediaUrl.substring(0, AppConstants.baseMediaUrl.length - 1)
        : AppConstants.baseMediaUrl;
    return '$base${path.startsWith('/') ? path : '/$path'}';
  }

  Future<void> _toggleBlock() async {
    if (widget.conversation.directUser == null) return;
    final targetId = widget.conversation.directUser!.id;
    final targetName = widget.conversation.directUser!.fullName;

    if (_isBlocked) {
      // Unblock
      try {
        await ApiService().unblockUser(targetId);
        if (mounted) {
          setState(() => _isBlocked = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Unblocked $targetName')),
          );
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } else {
      // Confirm Block
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Block $targetName?'),
          content: const Text('Blocked contacts will no longer be able to call you or send you messages.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Block', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );

      if (confirm == true) {
        setState(() => _isLoadingBlock = true);
        try {
          await ApiService().blockUser(targetId);
          if (mounted) {
            setState(() {
              _isBlocked = true;
              _isLoadingBlock = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Blocked $targetName')),
            );
          }
        } catch (e) {
          if (mounted) {
            setState(() => _isLoadingBlock = false);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
          }
        }
      }
    }
  }

  void _showReportDialog() {
    final directUser = widget.conversation.directUser;
    final reportedUserId = directUser?.id ?? 0;
    String selectedReason = 'Spam';
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Report ${widget.conversation.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Why are you reporting this contact?', style: TextStyle(fontSize: 13)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedReason,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: ['Spam', 'Harassment', 'Inappropriate Content', 'Other'].map((r) {
                  return DropdownMenuItem(value: r, child: Text(r));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => selectedReason = val);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Optional description...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.all(10),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await ApiService().reportUser({
                    'reportedUserId': reportedUserId,
                    'reason': selectedReason,
                    'description': descController.text.trim(),
                  });
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Report submitted. Thank you for your feedback.')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to submit report: $e')),
                    );
                  }
                }
              },
              child: const Text('Report', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF64748B);

    final avatarUrl = _resolveAvatar(widget.conversation.image);
    final direct = widget.conversation.directUser;
    final isOnline = direct?.isOnline == true;
    final aboutText = direct?.about ?? 'Hey there! I am using Chattrix.';
    final phoneText = direct?.phoneNumber ?? direct?.email ?? '';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B0F19) : const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textMain),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.isGroup ? 'Group info' : 'Contact info',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: textMain),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Profile Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              color: theme.colorScheme.surface,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: primaryColor.withValues(alpha: 0.15),
                    backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                    child: avatarUrl.isEmpty
                        ? Text(
                            widget.conversation.name.isNotEmpty
                                ? widget.conversation.name[0].toUpperCase()
                                : 'C',
                            style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: primaryColor),
                          )
                        : null,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.conversation.name,
                    style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: textMain),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.isGroup
                        ? 'Group · ${_contactDetails?['members']?.length ?? '...'} participants'
                        : (isOnline ? 'Online' : (direct?.lastSeenText ?? 'Offline')),
                    style: TextStyle(
                      fontSize: 13,
                      color: isOnline ? const Color(0xFF10B981) : textSecondary,
                      fontWeight: isOnline ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // About & Phone (for direct chats)
            if (!widget.isGroup) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: theme.colorScheme.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About and phone number',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: primaryColor),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      aboutText,
                      style: TextStyle(fontSize: 15, color: textMain),
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Text(
                      phoneText.isNotEmpty ? phoneText : 'No phone number available',
                      style: TextStyle(fontSize: 15, color: textMain),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Contact info',
                      style: TextStyle(fontSize: 12, color: textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Action List
            Container(
              color: theme.colorScheme.surface,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.perm_media_outlined, color: primaryColor),
                    title: Text('Media, links, and docs', style: TextStyle(color: textMain, fontSize: 15)),
                    trailing: Icon(Icons.chevron_right_rounded, color: textSecondary),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MediaLinksDocsScreen(conversationId: widget.conversation.id),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(Icons.search_rounded, color: primaryColor),
                    title: Text('Search messages', style: TextStyle(color: textMain, fontSize: 15)),
                    trailing: Icon(Icons.chevron_right_rounded, color: textSecondary),
                    onTap: () {
                      Navigator.pop(context);
                      if (widget.onSearchTap != null) widget.onSearchTap!();
                    },
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(
                      widget.conversation.isMuted ? Icons.notifications_off_rounded : Icons.notifications_outlined,
                      color: primaryColor,
                    ),
                    title: Text(
                      widget.conversation.isMuted ? 'Muted' : 'Mute notifications',
                      style: TextStyle(color: textMain, fontSize: 15),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded, color: textSecondary),
                    onTap: () {
                      Navigator.pop(context);
                      if (widget.onMuteTap != null) widget.onMuteTap!();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Danger Actions: Block & Report & Clear Chat
            Container(
              color: theme.colorScheme.surface,
              child: Column(
                children: [
                  if (!widget.isGroup) ...[
                    ListTile(
                      leading: Icon(
                        _isBlocked ? Icons.check_circle_outline_rounded : Icons.block_rounded,
                        color: const Color(0xFFEF4444),
                      ),
                      title: Text(
                        _isBlocked ? 'Unblock ${widget.conversation.name}' : 'Block ${widget.conversation.name}',
                        style: const TextStyle(color: Color(0xFFEF4444), fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                      trailing: _isLoadingBlock
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(color: Color(0xFFEF4444), strokeWidth: 2),
                            )
                          : null,
                      onTap: _toggleBlock,
                    ),
                    const Divider(height: 1, indent: 56),
                  ],
                  ListTile(
                    leading: const Icon(Icons.thumb_down_alt_outlined, color: Color(0xFFEF4444)),
                    title: Text(
                      'Report ${widget.isGroup ? 'group' : 'contact'}',
                      style: const TextStyle(color: Color(0xFFEF4444), fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                    onTap: _showReportDialog,
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
                    title: const Text(
                      'Clear chat',
                      style: TextStyle(color: Color(0xFFEF4444), fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      if (widget.onClearChatTap != null) widget.onClearChatTap!();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
