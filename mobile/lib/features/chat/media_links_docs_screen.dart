import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/api_service.dart';
import '../../../core/constants/app_constants.dart';
import 'widgets/media_preview_dialog.dart';

class MediaLinksDocsScreen extends StatefulWidget {
  final int conversationId;

  const MediaLinksDocsScreen({super.key, required this.conversationId});

  @override
  State<MediaLinksDocsScreen> createState() => _MediaLinksDocsScreenState();
}

class _MediaLinksDocsScreenState extends State<MediaLinksDocsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  List<Map<String, dynamic>> _mediaItems = [];
  List<Map<String, dynamic>> _linkItems = [];
  List<Map<String, dynamic>> _docItems = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadConversationContent();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadConversationContent() async {
    try {
      final res = await ApiService().getMessages(widget.conversationId, limit: 100);
      if (res.data != null && res.data['success'] == true) {
        final List rawMessages = res.data['data']?['messages'] ?? [];
        final mediaList = <Map<String, dynamic>>[];
        final linkList = <Map<String, dynamic>>[];
        final docList = <Map<String, dynamic>>[];

        final urlRegex = RegExp(r'(https?:\/\/[^\s]+)');

        for (final m in rawMessages) {
          final type = (m['messageType'] ?? m['message_type'] ?? '').toString().toUpperCase();
          final text = (m['messageText'] ?? m['message_text'] ?? '').toString();
          final media = m['media'];

          // 1. Media (IMAGE or VIDEO)
          if (type == 'IMAGE' || type == 'VIDEO' || (media != null && (type == 'IMAGE' || type == 'VIDEO'))) {
            mediaList.add({
              'id': m['id'],
              'type': type,
              'url': media?['url'],
              'thumbnail': media?['thumbnailUrl'],
              'fileName': media?['fileName'] ?? media?['originalName'] ?? 'Media',
              'createdAt': m['createdAt'] ?? m['created_at'],
            });
          }

          // 2. Documents (DOCUMENT or AUDIO)
          if (type == 'DOCUMENT' || (media != null && type == 'DOCUMENT')) {
            docList.add({
              'id': m['id'],
              'url': media?['url'],
              'fileName': media?['originalName'] ?? media?['fileName'] ?? 'Document',
              'mimeType': media?['mimeType'] ?? 'application/octet-stream',
              'fileSize': media?['fileSize'] ?? 0,
              'createdAt': m['createdAt'] ?? m['created_at'],
            });
          }

          // 3. Links extracted from text
          if (text.isNotEmpty) {
            final matches = urlRegex.allMatches(text);
            for (final match in matches) {
              final linkUrl = match.group(0);
              if (linkUrl != null && linkUrl.isNotEmpty) {
                linkList.add({
                  'id': m['id'],
                  'url': linkUrl,
                  'sender': m['senderName'] ?? m['sender_name'] ?? 'User',
                  'createdAt': m['createdAt'] ?? m['created_at'],
                });
              }
            }
          }
        }

        if (mounted) {
          setState(() {
            _mediaItems = mediaList;
            _linkItems = linkList;
            _docItems = docList;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _resolveUrl(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final base = AppConstants.baseMediaUrl.endsWith('/')
        ? AppConstants.baseMediaUrl.substring(0, AppConstants.baseMediaUrl.length - 1)
        : AppConstants.baseMediaUrl;
    return '$base${path.startsWith('/') ? path : '/$path'}';
  }

  String _formatFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B0F19) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textMain),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Media, links, and docs',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: textMain),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryColor,
          unselectedLabelColor: textSecondary,
          indicatorColor: primaryColor,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
          tabs: [
            Tab(text: 'Media (${_mediaItems.length})'),
            Tab(text: 'Links (${_linkItems.length})'),
            Tab(text: 'Docs (${_docItems.length})'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildMediaTab(context, isDark, primaryColor, textSecondary),
                _buildLinksTab(context, isDark, primaryColor, textMain, textSecondary),
                _buildDocsTab(context, isDark, primaryColor, textMain, textSecondary),
              ],
            ),
    );
  }

  Widget _buildEmptyState(String title, IconData icon, Color textSecondary) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: textSecondary.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(fontSize: 15, color: textSecondary, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaTab(BuildContext context, bool isDark, Color primaryColor, Color textSecondary) {
    if (_mediaItems.isEmpty) {
      return _buildEmptyState('No shared media', Icons.perm_media_outlined, textSecondary);
    }

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: _mediaItems.length,
      itemBuilder: (context, index) {
        final item = _mediaItems[index];
        final url = _resolveUrl(item['url']);
        final isVideo = item['type'] == 'VIDEO';

        return GestureDetector(
          onTap: () {
            if (url.isNotEmpty) {
              MediaPreviewDialog.show(
                context,
                mediaUrl: url,
                mediaType: item['type'] ?? 'IMAGE',
              );
            }
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                url.isNotEmpty
                    ? Image.network(
                        url,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: isDark ? const Color(0xFF1E2433) : const Color(0xFFE2E8F0),
                          child: Icon(Icons.broken_image_rounded, color: textSecondary),
                        ),
                      )
                    : Container(
                        color: isDark ? const Color(0xFF1E2433) : const Color(0xFFE2E8F0),
                        child: Icon(Icons.image_outlined, color: textSecondary),
                      ),
                if (isVideo)
                  Container(
                    color: Colors.black38,
                    child: const Center(
                      child: Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 36),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLinksTab(
    BuildContext context,
    bool isDark,
    Color primaryColor,
    Color textMain,
    Color textSecondary,
  ) {
    if (_linkItems.isEmpty) {
      return _buildEmptyState('No shared links', Icons.link_rounded, textSecondary);
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _linkItems.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = _linkItems[index];
        final url = item['url']?.toString() ?? '';
        final dateStr = item['createdAt'] != null
            ? DateFormat('MMM d, y · hh:mm a').format(DateTime.parse(item['createdAt'].toString()).toLocal())
            : '';

        return ListTile(
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.link_rounded, color: primaryColor, size: 22),
          ),
          title: Text(
            url,
            style: TextStyle(fontSize: 14, color: primaryColor, decoration: TextDecoration.underline),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: dateStr.isNotEmpty
              ? Text(dateStr, style: TextStyle(fontSize: 12, color: textSecondary))
              : null,
          trailing: Icon(Icons.open_in_new_rounded, size: 18, color: textSecondary),
          onTap: () async {
            final uri = Uri.tryParse(url);
            if (uri != null && await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
        );
      },
    );
  }

  Widget _buildDocsTab(
    BuildContext context,
    bool isDark,
    Color primaryColor,
    Color textMain,
    Color textSecondary,
  ) {
    if (_docItems.isEmpty) {
      return _buildEmptyState('No shared documents', Icons.description_outlined, textSecondary);
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _docItems.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = _docItems[index];
        final url = _resolveUrl(item['url']);
        final fileName = item['fileName']?.toString() ?? 'Document';
        final fileSize = _formatFileSize(item['fileSize'] is int ? item['fileSize'] : 0);
        final dateStr = item['createdAt'] != null
            ? DateFormat('MMM d, y').format(DateTime.parse(item['createdAt'].toString()).toLocal())
            : '';

        return ListTile(
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFEF4444), size: 24),
          ),
          title: Text(
            fileName,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textMain),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '$fileSize · $dateStr',
            style: TextStyle(fontSize: 12, color: textSecondary),
          ),
          trailing: Icon(Icons.download_rounded, size: 20, color: primaryColor),
          onTap: () async {
            if (url.isNotEmpty) {
              final uri = Uri.tryParse(url);
              if (uri != null && await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            }
          },
        );
      },
    );
  }
}
