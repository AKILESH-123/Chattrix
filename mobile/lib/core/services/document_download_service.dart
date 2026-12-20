import 'dart:io';
import 'package:dio/dio.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_constants.dart';

class DocumentDownloadService {
  static final DocumentDownloadService _instance = DocumentDownloadService._internal();
  factory DocumentDownloadService() => _instance;
  DocumentDownloadService._internal();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 5),
    ),
  );

  /// Resolves device-accessible directory for persistent document storage
  Future<Directory> getDocumentsDirectory() async {
    Directory baseDir;
    try {
      if (!kIsWeb && Platform.isAndroid) {
        // Prefer external storage app directory on Android for accessible downloads
        final extDir = await getExternalStorageDirectory();
        baseDir = extDir ?? await getApplicationDocumentsDirectory();
      } else {
        baseDir = await getApplicationDocumentsDirectory();
      }
    } catch (_) {
      baseDir = await getApplicationDocumentsDirectory();
    }

    final chattrixDocsDir = Directory('${baseDir.path}/Chattrix/Documents');
    if (!await chattrixDocsDir.exists()) {
      await chattrixDocsDir.create(recursive: true);
    }
    return chattrixDocsDir;
  }

  /// Sanitizes file name to prevent directory traversal or invalid filesystem characters
  String sanitizeFileName(String name) {
    return name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();
  }

  /// Gets local destination file path
  Future<String> getLocalFilePath(String fileName) async {
    final dir = await getDocumentsDirectory();
    final sanitized = sanitizeFileName(fileName);
    return '${dir.path}/$sanitized';
  }

  /// Checks if file already exists locally with valid non-zero size
  Future<bool> isFileDownloaded(String fileName) async {
    try {
      final path = await getLocalFilePath(fileName);
      final file = File(path);
      return await file.exists() && (await file.length()) > 0;
    } catch (e) {
      return false;
    }
  }

  /// Resolves any URL or storage path to an HTTP downloadable URL
  Future<String> resolveDownloadUrl(String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';

    // If Firebase Storage GS URL
    if (trimmed.startsWith('gs://')) {
      try {
        final ref = FirebaseStorage.instance.refFromURL(trimmed);
        return await ref.getDownloadURL();
      } catch (e) {
        debugPrint('[DownloadService] Resolve gs URL error: $e');
      }
    }

    // If Firebase Storage reference path
    if (trimmed.startsWith('chat_documents/') || trimmed.startsWith('/chat_documents/')) {
      try {
        final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
        final ref = FirebaseStorage.instance.ref(cleanPath);
        return await ref.getDownloadURL();
      } catch (e) {
        debugPrint('[DownloadService] Resolve storage path error: $e');
      }
    }

    // Direct HTTP / HTTPS URL
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    // Backend relative storage path (/uploads/documents/...)
    final base = AppConstants.baseMediaUrl.endsWith('/')
        ? AppConstants.baseMediaUrl.substring(0, AppConstants.baseMediaUrl.length - 1)
        : AppConstants.baseMediaUrl;
    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$base$path';
  }

  /// Downloads document to local storage with progress callback
  Future<String> downloadDocument({
    required String rawUrl,
    required String fileName,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) async {
    final finalPath = await getLocalFilePath(fileName);
    final file = File(finalPath);

    // If already downloaded, return path immediately
    if (await file.exists() && (await file.length()) > 0) {
      return finalPath;
    }

    // Resolve URL to real downloadable URL
    final downloadUrl = await resolveDownloadUrl(rawUrl);
    if (downloadUrl.isEmpty) {
      throw Exception('Invalid download URL for document: $fileName');
    }

    final tempPath = '$finalPath.tmp';
    final tempFile = File(tempPath);
    if (await tempFile.exists()) {
      await tempFile.delete();
    }

    try {
      await _dio.download(
        downloadUrl,
        tempPath,
        onReceiveProgress: onProgress,
        cancelToken: cancelToken,
      );

      // Verify downloaded temp file
      if (await tempFile.exists() && (await tempFile.length()) > 0) {
        if (await file.exists()) {
          await file.delete();
        }
        await tempFile.rename(finalPath);
        return finalPath;
      } else {
        throw Exception('Downloaded file is empty');
      }
    } catch (e) {
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  /// Opens the downloaded file using device's default application
  Future<OpenResult> openDocument(
    String localPath, {
    String? mimeType,
    String? remoteUrl,
  }) async {
    final file = File(localPath);
    if (!await file.exists()) {
      throw Exception('File does not exist on device.');
    }

    String? type = mimeType;
    if (type == null || type.isEmpty || type == 'application/octet-stream') {
      final ext = localPath.split('.').last.toLowerCase();
      switch (ext) {
        case 'pdf':
          type = 'application/pdf';
          break;
        case 'doc':
          type = 'application/msword';
          break;
        case 'docx':
          type = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
          break;
        case 'xls':
          type = 'application/vnd.ms-excel';
          break;
        case 'xlsx':
          type = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
          break;
        case 'ppt':
          type = 'application/vnd.ms-powerpoint';
          break;
        case 'pptx':
          type = 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
          break;
        case 'txt':
          type = 'text/plain';
          break;
        case 'zip':
          type = 'application/zip';
          break;
        case 'csv':
          type = 'text/csv';
          break;
      }
    }

    try {
      return await OpenFilex.open(localPath, type: type);
    } on MissingPluginException {
      debugPrint('[DownloadService] open_filex MissingPluginException: plugin not registered in running build.');
      // Attempt fallback using url_launcher for file URI
      try {
        final uri = Uri.file(localPath);
        final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (launched) {
          return OpenResult(type: ResultType.done, message: 'Opened via system launcher');
        }
      } catch (e) {
        debugPrint('[DownloadService] Local uri launch fallback error: $e');
      }

      if (remoteUrl != null && remoteUrl.isNotEmpty) {
        try {
          final downloadUrl = await resolveDownloadUrl(remoteUrl);
          if (downloadUrl.isNotEmpty) {
            final uri = Uri.parse(downloadUrl);
            final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
            if (launched) {
              return OpenResult(type: ResultType.done, message: 'Opened remote URL in browser');
            }
          }
        } catch (_) {}
      }

      return OpenResult(
        type: ResultType.error,
        message: 'A fresh app build is required for the file viewer. Please stop and re-run "flutter run".',
      );
    } catch (e) {
      debugPrint('[DownloadService] openDocument error: $e');
      return OpenResult(type: ResultType.error, message: e.toString());
    }
  }
}
