import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:open_filex/open_filex.dart';
import '../../../../core/models/message_model.dart';
import '../../../../core/services/document_download_service.dart';

enum DocumentDownloadStatus {
  idle,
  downloading,
  downloaded,
  error,
}

class DocumentMessageBubble extends StatefulWidget {
  final MessageModel message;
  final bool isMe;

  const DocumentMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  State<DocumentMessageBubble> createState() => _DocumentMessageBubbleState();
}

class _DocumentMessageBubbleState extends State<DocumentMessageBubble> {
  DocumentDownloadStatus _status = DocumentDownloadStatus.idle;
  double _progress = 0.0;
  String? _localPath;
  String? _errorMessage;
  CancelToken? _cancelToken;

  @override
  void initState() {
    super.initState();
    _checkLocalFile();
  }

  String get _fileName =>
      widget.message.media?.originalName ??
      widget.message.media?.fileName ??
      'document';

  String get _rawUrl => widget.message.media?.url ?? '';

  int get _fileSize => widget.message.media?.fileSize ?? 0;

  String get _fileExtension {
    final name = _fileName;
    final dotIdx = name.lastIndexOf('.');
    return dotIdx != -1 ? name.substring(dotIdx + 1).toUpperCase() : 'DOC';
  }

  Future<void> _checkLocalFile() async {
    final service = DocumentDownloadService();
    final isDownloaded = await service.isFileDownloaded(_fileName);
    if (isDownloaded && mounted) {
      final path = await service.getLocalFilePath(_fileName);
      setState(() {
        _status = DocumentDownloadStatus.downloaded;
        _localPath = path;
      });
    }
  }

  Future<void> _startDownload() async {
    if (_rawUrl.isEmpty) {
      setState(() {
        _status = DocumentDownloadStatus.error;
        _errorMessage = 'Download link is unavailable.';
      });
      return;
    }

    setState(() {
      _status = DocumentDownloadStatus.downloading;
      _progress = 0.0;
      _errorMessage = null;
      _cancelToken = CancelToken();
    });

    try {
      final path = await DocumentDownloadService().downloadDocument(
        rawUrl: _rawUrl,
        fileName: _fileName,
        cancelToken: _cancelToken,
        onProgress: (received, total) {
          if (total > 0 && mounted) {
            setState(() {
              _progress = (received / total).clamp(0.0, 1.0);
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _status = DocumentDownloadStatus.downloaded;
          _localPath = path;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _status = DocumentDownloadStatus.error;
          _errorMessage = 'Unable to download this document. Please try again.';
        });
      }
    }
  }

  void _cancelDownload() {
    _cancelToken?.cancel('User cancelled download');
    setState(() {
      _status = DocumentDownloadStatus.idle;
      _progress = 0.0;
    });
  }

  Future<void> _openDocument() async {
    if (_localPath == null) return;
    try {
      final result = await DocumentDownloadService().openDocument(
        _localPath!,
        mimeType: widget.message.media?.mimeType,
        remoteUrl: _rawUrl,
      );
      if (result.type != ResultType.done && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.type == ResultType.noAppToOpen
                  ? 'No app found to open $_fileExtension file. Please install a compatible viewer.'
                  : result.message,
            ),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open file: $e'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  IconData _getFileIcon(String ext) {
    switch (ext) {
      case 'PDF':
        return Icons.picture_as_pdf_rounded;
      case 'DOC':
      case 'DOCX':
        return Icons.description_rounded;
      case 'XLS':
      case 'XLSX':
      case 'CSV':
        return Icons.table_chart_rounded;
      case 'PPT':
      case 'PPTX':
        return Icons.slideshow_rounded;
      case 'ZIP':
      case 'RAR':
        return Icons.folder_zip_rounded;
      case 'TXT':
        return Icons.text_snippet_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Color _getFileColor(String ext) {
    switch (ext) {
      case 'PDF':
        return const Color(0xFFEF4444);
      case 'DOC':
      case 'DOCX':
        return const Color(0xFF2563EB);
      case 'XLS':
      case 'XLSX':
      case 'CSV':
        return const Color(0xFF10B981);
      case 'PPT':
      case 'PPTX':
        return const Color(0xFFF97316);
      case 'ZIP':
      case 'RAR':
        return const Color(0xFF8B5CF6);
      case 'TXT':
        return const Color(0xFF6B7280);
      default:
        return const Color(0xFF6C4DF6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    final ext = _fileExtension;
    final fileColor = _getFileColor(ext);
    final fileIcon = _getFileIcon(ext);
    final formattedSize = _formatSize(_fileSize);

    final cardBg = widget.isMe
        ? Colors.black.withValues(alpha: 0.15)
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC));
    final textColor = widget.isMe ? Colors.white : theme.colorScheme.onSurface;
    final subtextColor = widget.isMe ? Colors.white70 : const Color(0xFF64748B);

    return InkWell(
      onTap: () {
        if (_status == DocumentDownloadStatus.downloaded) {
          _openDocument();
        } else if (_status == DocumentDownloadStatus.idle || _status == DocumentDownloadStatus.error) {
          _startDownload();
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 250,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: widget.isMe
                ? Colors.white12
                : (isDark ? const Color(0xFF293244) : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top row: File Icon + File Name & Meta
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // File extension badge / icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: fileColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(fileIcon, color: fileColor, size: 26),
                  ),
                ),
                const SizedBox(width: 10),

                // File Name & Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _fileName,
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formattedSize.isNotEmpty ? '$ext • $formattedSize' : ext,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: subtextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Divider(height: 1, color: widget.isMe ? Colors.white12 : (isDark ? const Color(0xFF293244) : const Color(0xFFE2E8F0))),
            const SizedBox(height: 8),

            // Bottom action section according to status
            _buildActionSection(context, primaryColor, subtextColor),
          ],
        ),
      ),
    );
  }

  Widget _buildActionSection(BuildContext context, Color primaryColor, Color subtextColor) {
    switch (_status) {
      case DocumentDownloadStatus.idle:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.arrow_downward_rounded,
              size: 16,
              color: widget.isMe ? Colors.white : primaryColor,
            ),
            const SizedBox(width: 6),
            Text(
              'Download',
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: widget.isMe ? Colors.white : primaryColor,
              ),
            ),
          ],
        );

      case DocumentDownloadStatus.downloading:
        final pct = (_progress * 100).toInt();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Downloading...',
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: subtextColor,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      '$pct%',
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: widget.isMe ? Colors.white : primaryColor,
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: _cancelDownload,
                      child: Icon(
                        Icons.cancel_rounded,
                        size: 16,
                        color: subtextColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _progress,
                minHeight: 4,
                backgroundColor: widget.isMe ? Colors.white24 : const Color(0xFFE2E8F0),
                valueColor: AlwaysStoppedAnimation<Color>(
                  widget.isMe ? Colors.white : primaryColor,
                ),
              ),
            ),
          ],
        );

      case DocumentDownloadStatus.downloaded:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 15,
                  color: Color(0xFF10B981),
                ),
                const SizedBox(width: 4),
                Text(
                  'Downloaded',
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: _openDocument,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: widget.isMe ? Colors.white24 : primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Open',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: widget.isMe ? Colors.white : primaryColor,
                  ),
                ),
              ),
            ),
          ],
        );

      case DocumentDownloadStatus.error:
        return Row(
          children: [
            const Icon(Icons.error_outline_rounded, size: 15, color: Color(0xFFEF4444)),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                _errorMessage ?? 'Download failed',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: const Color(0xFFEF4444),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            GestureDetector(
              onTap: _startDownload,
              child: Text(
                'Retry',
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: widget.isMe ? Colors.white : primaryColor,
                ),
              ),
            ),
          ],
        );
    }
  }
}
