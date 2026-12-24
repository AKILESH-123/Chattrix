import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:record/record.dart';
import '../../core/models/conversation_model.dart';
import '../../core/models/message_model.dart';
import '../../core/models/user_model.dart';
import '../../core/services/api_service.dart';
import '../../core/services/socket_service.dart';
import '../../core/constants/app_constants.dart';
import '../auth/auth_provider.dart';
import 'message_bubble.dart';
import 'widgets/date_separator.dart';
import '../calls/active_call_screen.dart';
import 'widgets/attachment_bottom_sheet.dart';
import 'widgets/emoji_picker_panel.dart';
import 'widgets/voice_recording_bar.dart';
import 'widgets/media_preview_dialog.dart';
import 'widgets/contact_picker_sheet.dart';
import 'widgets/location_picker_dialog.dart';
import 'widgets/chat_options_menu.dart';
import 'widgets/mute_notifications_dialog.dart';
import 'widgets/disappearing_messages_dialog.dart';
import 'widgets/chat_theme_dialog.dart';
import 'widgets/more_submenu_sheet.dart';
import 'create_group_screen.dart';
import 'view_contact_screen.dart';
import 'media_links_docs_screen.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  final ConversationModel conversation;

  const ChatRoomScreen({super.key, required this.conversation});

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  late ConversationModel _conversation;
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  List<MessageModel> _messages = [];
  bool _isLoading = true;
  bool _isTyping = false;
  String? _typingUser;
  MessageModel? _replyingTo;
  MessageModel? _editingMessage;
  StreamSubscription? _msgSub;
  StreamSubscription? _deliveredSub;
  StreamSubscription? _readSub;
  StreamSubscription? _typingSub;

  // Composer & Attachment States
  bool _showEmojiPicker = false;
  bool _isRecording = false;
  bool _isUploading = false;
  String? _uploadStatusText;
  AudioRecorder? _audioRecorder;
  String? _currentRecordingPath;

  // Chat Options & Search States
  bool _isSearching = false;
  final TextEditingController _chatSearchController = TextEditingController();
  String _searchQuery = '';
  List<int> _searchMatchIndices = [];
  int _currentSearchMatchIndex = 0;
  String _chatTheme = 'default';
  bool _isBlocked = false;

  @override
  void initState() {
    super.initState();
    _conversation = widget.conversation;
    SocketService().activeConversationId = widget.conversation.id;
    _fetchMessages();
    _fetchConversationDetails();
    _initSocketRoom();
  }

  Future<void> _fetchConversationDetails() async {
    try {
      final res = await ApiService().getConversationById(_conversation.id);
      if (res.data != null && res.data['success'] == true) {
        final convData = res.data['data']?['conversation'];
        if (convData != null && mounted) {
          final members = (convData['members'] as List?) ?? [];
          final myUser = ref.read(authProvider).user;
          final otherMember = members.firstWhere(
            (m) => m['user_id'] != myUser?.id,
            orElse: () => null,
          );

          if (otherMember != null) {
            final otherPhoto = otherMember['profile_image']?.toString();
            final otherName = otherMember['full_name']?.toString() ?? _conversation.name;
            final otherIsOnline = otherMember['is_online'] == 1 || otherMember['is_online'] == true;

            setState(() {
              _conversation = _conversation.copyWith(
                name: _conversation.conversationType == 'DIRECT' ? otherName : _conversation.name,
                image: _conversation.conversationType == 'DIRECT' ? (otherPhoto ?? _conversation.image) : _conversation.image,
                disappearingDuration: convData['disappearing_duration'] ?? _conversation.disappearingDuration,
                themePreference: convData['theme_preference'] ?? _conversation.themePreference,
                isMuted: convData['is_muted'] == 1 || convData['is_muted'] == true,
                directUser: UserModel(
                  id: otherMember['user_id'] is int ? otherMember['user_id'] : int.tryParse(otherMember['user_id'].toString()) ?? 0,
                  uuid: otherMember['uuid']?.toString() ?? '',
                  email: otherMember['email']?.toString() ?? '',
                  role: 'USER',
                  fullName: otherName,
                  username: otherMember['username']?.toString(),
                  profileImage: otherPhoto,
                  isOnline: otherIsOnline,
                  lastSeen: otherMember['last_seen'] != null ? DateTime.tryParse(otherMember['last_seen'].toString()) : null,
                ),
              );
              _chatTheme = convData['theme_preference'] ?? 'default';
            });
          } else {
            setState(() {
              _conversation = _conversation.copyWith(
                disappearingDuration: convData['disappearing_duration'] ?? _conversation.disappearingDuration,
                themePreference: convData['theme_preference'] ?? _conversation.themePreference,
                isMuted: convData['is_muted'] == 1 || convData['is_muted'] == true,
              );
              _chatTheme = convData['theme_preference'] ?? 'default';
            });
          }
        }
      }
      _checkBlockStatus();
    } catch (e) {
      debugPrint('[ChatRoom] Fetch conversation details error: $e');
    }
  }

  Future<void> _checkBlockStatus() async {
    if (_conversation.conversationType == 'GROUP' || _conversation.directUser == null) return;
    try {
      final res = await ApiService().getBlockedUsers();
      if (res.data != null && res.data['success'] == true) {
        final List blocked = res.data['data']?['blockedUsers'] ?? [];
        final targetId = _conversation.directUser!.id;
        final isBlk = blocked.any((b) => b['blocked_user_id'] == targetId || b['id'] == targetId);
        if (mounted) setState(() => _isBlocked = isBlk);
      }
    } catch (_) {}
  }

  void _markAsRead() async {
    try {
      final myUser = ref.read(authProvider).user;
      final unreadIncoming = _messages.where((m) => m.senderId != myUser?.id && m.status != 'READ').toList();
      if (unreadIncoming.isEmpty) return;
      
      // Call REST mark as read endpoint
      await ApiService().markConversationAsRead(widget.conversation.id);

      // Emit socket markRead
      final ids = unreadIncoming.map((m) => m.id).toList();
      SocketService().markRead(widget.conversation.id, ids);

      // Locally mark incoming messages as READ
      if (mounted) {
        setState(() {
          _messages = _messages.map((m) {
            if (m.senderId != myUser?.id && ids.contains(m.id)) {
              return m.copyWith(status: 'READ');
            }
            return m;
          }).toList();
        });
      }
    } catch (e) {
      debugPrint('[ChatRoom] Mark as read failed: $e');
    }
  }

  void _initSocketRoom() {
    final socket = SocketService();
    socket.joinConversation(widget.conversation.id);

    // Listen for new messages
    _msgSub = socket.onMessageNew.listen((data) {
      final convId = data['conversationId'] is int
          ? data['conversationId']
          : int.tryParse(data['conversationId']?.toString() ?? '');

      if (convId != widget.conversation.id || !mounted) return;

      final newMsg = MessageModel.fromJson(data);
      final myUser = ref.read(authProvider).user;

      // Prevent the same message from being displayed more than once.
      final alreadyExists = _messages.any((m) => m.id == newMsg.id);

      if (!alreadyExists) {
        setState(() {
          _messages.add(newMsg);
          _messages.sort((a, b) => a.id.compareTo(b.id));
        });

        _scrollToBottom();
      }

      // Mark incoming messages as read while viewing this conversation.
      if (newMsg.senderId != myUser?.id) {
        _markAsRead();
      }
    });

    // Listen for delivery receipts in real-time (double grey ticks for sender)
    _deliveredSub = socket.onMessageDelivered.listen((data) {
      final convId = data['conversationId'] is int 
          ? data['conversationId'] 
          : int.tryParse(data['conversationId']?.toString() ?? '');
      final messageId = data['messageId'] is int
          ? data['messageId']
          : int.tryParse(data['messageId']?.toString() ?? '');
      if (convId == widget.conversation.id && mounted) {
        setState(() {
          _messages = _messages.map((m) {
            if ((messageId == null || m.id == messageId) && m.status == 'SENT') {
              return m.copyWith(status: 'DELIVERED');
            }
            return m;
          }).toList();
        });
      }
    });

    // Listen for read receipts in real-time (double blue ticks update for sender)
    _readSub = socket.onMessageRead.listen((data) {
      final convId = data['conversationId'] is int 
          ? data['conversationId'] 
          : int.tryParse(data['conversationId']?.toString() ?? '');
      if (convId == widget.conversation.id) {
        final rawIds = data['messageIds'];
        final List<int> ids = rawIds is List 
            ? rawIds.map((id) => id is int ? id : int.tryParse(id.toString()) ?? 0).toList() 
            : [];
        final readBy = data['readBy'] is int
            ? data['readBy']
            : int.tryParse(data['readBy']?.toString() ?? '');
        final myUser = ref.read(authProvider).user;

        // ONLY mark sender's messages as READ if readBy is the recipient (another user)
        if (mounted && readBy != null && myUser != null && readBy != myUser.id) {
          setState(() {
            _messages = _messages.map((m) {
              // Only outgoing messages sent by myUser get marked READ when recipient reads them
              if (m.senderId == myUser.id) {
                if (ids.isEmpty || ids.contains(m.id)) {
                  return m.copyWith(status: 'READ');
                }
              }
              return m;
            }).toList();
          });
        }
      }
    });

    // Listen for typing events
    _typingSub = socket.onTyping.listen((data) {
      if (data['conversationId'] == widget.conversation.id) {
        setState(() {
          _isTyping = data['isTyping'] == true;
          _typingUser = data['username'];
        });
      }
    });
  }

  bool _isRefreshingMessages = false;

  Future<void> _fetchMessages({bool isPullToRefresh = false}) async {
    if (_isRefreshingMessages) return;
    _isRefreshingMessages = true;

    try {
      if (!isPullToRefresh && _messages.isEmpty) {
        setState(() => _isLoading = true);
      }
      final res = await ApiService().getMessages(widget.conversation.id);
      if (res.data != null && res.data['success'] == true) {
        final List list = res.data['data']['messages'] ?? [];
        final fetched = list.map((m) => MessageModel.fromJson(m)).toList();
        
        if (mounted) {
          setState(() {
            // Deduplicate by message ID while preserving message list order
            final Map<int, MessageModel> msgMap = {};
            for (final m in _messages) {
              msgMap[m.id] = m;
            }
            for (final m in fetched) {
              msgMap[m.id] = m;
            }
            _messages = msgMap.values.toList()..sort((a, b) => a.id.compareTo(b.id));
            _isLoading = false;
          });

          if (!isPullToRefresh) {
            _scrollToBottom();
          }

          // Mark incoming unread messages as read only when inside this room
          _markAsRead();
        }
      } else {
        if (mounted) {
          setState(() => _isLoading = false);
          if (isPullToRefresh) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Unable to refresh messages. Please try again.'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        if (isPullToRefresh) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No internet connection. Unable to refresh messages.'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } finally {
      _isRefreshingMessages = false;
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final myUser = ref.read(authProvider).user;
    _textController.clear();
    SocketService().sendTyping(widget.conversation.id, false, myUser?.username ?? '');

    if (_editingMessage != null) {
      // Edit mode
      await ApiService().editMessage(_editingMessage!.id, text);
      setState(() => _editingMessage = null);
      _fetchMessages();
      return;
    }

    // New Message
    await ApiService().sendMessage({
      'conversationId': widget.conversation.id,
      'messageType': 'TEXT',
      'messageText': text,
      'replyToMessageId': _replyingTo?.id,
    });

    setState(() => _replyingTo = null);
    _fetchMessages();
  }

  // --- EMOJI PICKER HANDLERS ---
  void _toggleEmojiPicker() {
    if (_showEmojiPicker) {
      setState(() => _showEmojiPicker = false);
      _focusNode.requestFocus();
    } else {
      FocusScope.of(context).unfocus();
      setState(() => _showEmojiPicker = true);
    }
  }

  void _onEmojiSelected(String emoji) {
    final text = _textController.text;
    final selection = _textController.selection;
    final start = selection.baseOffset < 0 ? text.length : selection.baseOffset;
    final end = selection.extentOffset < 0 ? text.length : selection.extentOffset;
    final newText = text.replaceRange(start, end, emoji);
    _textController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + emoji.length),
    );
    setState(() {});
  }

  void _onEmojiBackspace() {
    final text = _textController.text;
    final selection = _textController.selection;
    final start = selection.baseOffset < 0 ? text.length : selection.baseOffset;
    if (start > 0) {
      final runes = text.runes.toList();
      if (runes.isNotEmpty) {
        runes.removeLast();
        _textController.text = String.fromCharCodes(runes);
        _textController.selection = TextSelection.collapsed(offset: _textController.text.length);
        setState(() {});
      }
    }
  }

  // --- ATTACHMENT SHEET & HANDLERS ---
  void _openAttachmentSheet() async {
    if (_showEmojiPicker) {
      setState(() => _showEmojiPicker = false);
    }
    FocusScope.of(context).unfocus();

    final selected = await AttachmentBottomSheet.show(context);
    if (selected == null) return;

    switch (selected) {
      case AttachmentType.document:
        _handleDocumentPicker();
        break;
      case AttachmentType.camera:
        _handleCameraCapture();
        break;
      case AttachmentType.gallery:
        _handleGalleryPicker();
        break;
      case AttachmentType.audio:
        _startVoiceRecording();
        break;
      case AttachmentType.location:
        _handleLocationPicker();
        break;
      case AttachmentType.contact:
        _handleContactPicker();
        break;
    }
  }

  String _lookupMimeType(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'ppt':
        return 'application/vnd.ms-powerpoint';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      case 'txt':
        return 'text/plain';
      case 'zip':
        return 'application/zip';
      case 'csv':
        return 'text/csv';
      default:
        return 'application/octet-stream';
    }
  }

  Future<void> _handleDocumentPicker() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'zip', 'csv'],
      );

      if (result != null && result.files.single.path != null) {
        final file = result.files.single;
        if (!mounted) return;

        final confirmed = await DocumentPreviewDialog.show(
          context,
          fileName: file.name,
          filePath: file.path!,
          fileSize: file.size,
        );

        if (confirmed == true) {
          _uploadAndSendDocument(
            filePath: file.path!,
            fileName: file.name,
            fileSize: file.size,
          );
        }
      }
    } catch (e) {
      debugPrint('[ChatRoom] Pick document error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick document: $e')),
        );
      }
    }
  }

  Future<void> _uploadAndSendDocument({
    required String filePath,
    required String fileName,
    required int fileSize,
  }) async {
    setState(() {
      _isUploading = true;
      _uploadStatusText = 'Uploading document...';
    });

    try {
      final file = File(filePath);
      final mimeType = _lookupMimeType(fileName);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final safeFileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final storagePath = 'chat_documents/${widget.conversation.id}/${timestamp}_$safeFileName';

      String downloadUrl = '';
      try {
        final storageRef = FirebaseStorage.instance.ref().child(storagePath);
        final metadata = SettableMetadata(
          contentType: mimeType,
          customMetadata: {
            'originalName': fileName,
            'conversationId': widget.conversation.id.toString(),
          },
        );

        final uploadTask = storageRef.putFile(file, metadata);
        final snapshot = await uploadTask;
        downloadUrl = await snapshot.ref.getDownloadURL();
        debugPrint('[ChatRoom] Document uploaded to Firebase Storage: $downloadUrl');
      } catch (fbError) {
        debugPrint('[ChatRoom] Firebase Storage upload error (falling back to backend upload): $fbError');
      }

      int? mediaId;

      if (downloadUrl.isNotEmpty) {
        try {
          final regRes = await ApiService().registerMedia({
            'fileName': '${timestamp}_$safeFileName',
            'originalName': fileName,
            'mimeType': mimeType,
            'fileSize': fileSize,
            'downloadUrl': downloadUrl,
            'storagePath': storagePath,
            'mediaType': 'DOCUMENT',
          });

          if (regRes.data != null && regRes.data['success'] == true) {
            mediaId = regRes.data['data']?['media']?['id'];
          }
        } catch (regError) {
          debugPrint('[ChatRoom] Error registering Firebase media with backend: $regError');
        }
      }

      // Backend fallback if Firebase direct upload or registration failed
      if (mediaId == null) {
        debugPrint('[ChatRoom] Falling back to backend media upload for $filePath');
        final uploadRes = await ApiService().uploadMedia(filePath);
        if (uploadRes.data != null && uploadRes.data['success'] == true) {
          mediaId = uploadRes.data['data']?['media']?['id'];
        }
      }

      if (mediaId != null) {
        await ApiService().sendMessage({
          'conversationId': widget.conversation.id,
          'messageType': 'DOCUMENT',
          'messageText': fileName,
          'mediaId': mediaId,
          'replyToMessageId': _replyingTo?.id,
        });

        if (mounted) {
          setState(() {
            _replyingTo = null;
          });
          _fetchMessages();
        }
      } else {
        throw Exception('Failed to process document media');
      }
    } catch (e) {
      debugPrint('[ChatRoom] Send document error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send document: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadStatusText = null;
        });
      }
    }
  }

  Future<void> _handleCameraCapture() async {
    try {
      final picker = ImagePicker();
      final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
      if (photo != null && mounted) {
        await ImagePreviewScreen.show(
          context,
          imagePaths: [photo.path],
          onSend: (paths, caption) {
            _uploadAndSendMedia(
              filePath: paths.first,
              messageType: 'IMAGE',
              caption: caption,
            );
          },
        );
      }
    } catch (e) {
      debugPrint('[ChatRoom] Camera error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera access failed: $e')),
        );
      }
    }
  }

  Future<void> _handleGalleryPicker() async {
    try {
      final picker = ImagePicker();
      final images = await picker.pickMultiImage(imageQuality: 85);
      if (images.isNotEmpty && mounted) {
        await ImagePreviewScreen.show(
          context,
          imagePaths: images.map((img) => img.path).toList(),
          onSend: (paths, caption) async {
            for (int i = 0; i < paths.length; i++) {
              await _uploadAndSendMedia(
                filePath: paths[i],
                messageType: 'IMAGE',
                caption: i == 0 ? caption : null,
              );
            }
          },
        );
      }
    } catch (e) {
      debugPrint('[ChatRoom] Gallery error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gallery selection failed: $e')),
        );
      }
    }
  }

  Future<void> _startVoiceRecording() async {
    try {
      _audioRecorder ??= AudioRecorder();
      final hasPermission = await _audioRecorder!.hasPermission();
      if (!hasPermission) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Microphone permission is required to record voice messages.')),
          );
        }
        return;
      }

      final tempDir = Directory.systemTemp;
      _currentRecordingPath = '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _audioRecorder!.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: _currentRecordingPath!,
      );

      setState(() {
        _isRecording = true;
      });
    } catch (e) {
      debugPrint('[ChatRoom] Start recording error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start recording: $e')),
        );
      }
    }
  }

  Future<void> _cancelVoiceRecording() async {
    try {
      if (_audioRecorder != null && _isRecording) {
        await _audioRecorder!.stop();
        if (_currentRecordingPath != null) {
          final file = File(_currentRecordingPath!);
          if (await file.exists()) {
            await file.delete();
          }
        }
      }
    } catch (e) {
      debugPrint('[ChatRoom] Cancel recording error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isRecording = false;
          _currentRecordingPath = null;
        });
      }
    }
  }

  Future<void> _sendVoiceRecording() async {
    try {
      if (_audioRecorder != null && _isRecording) {
        final path = await _audioRecorder!.stop();
        setState(() => _isRecording = false);

        if (path != null && path.isNotEmpty) {
          _uploadAndSendMedia(
            filePath: path,
            messageType: 'AUDIO',
          );
        }
      }
    } catch (e) {
      debugPrint('[ChatRoom] Send recording error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isRecording = false;
          _currentRecordingPath = null;
        });
      }
    }
  }

  void _handleLocationPicker() {
    LocationPickerDialog.show(
      context,
      onLocationSelected: (lat, lng, name) async {
        try {
          await ApiService().sendMessage({
            'conversationId': widget.conversation.id,
            'messageType': 'LOCATION',
            'latitude': lat,
            'longitude': lng,
            'locationName': name,
          });
          _fetchMessages();
        } catch (e) {
          debugPrint('[ChatRoom] Send location error: $e');
        }
      },
    );
  }

  void _handleContactPicker() {
    ContactPickerSheet.show(
      context,
      onContactSelected: (name, phone) async {
        try {
          await ApiService().sendMessage({
            'conversationId': widget.conversation.id,
            'messageType': 'CONTACT',
            'contactName': name,
            'contactPhone': phone,
          });
          _fetchMessages();
        } catch (e) {
          debugPrint('[ChatRoom] Send contact error: $e');
        }
      },
    );
  }

  Future<void> _uploadAndSendMedia({
    required String filePath,
    required String messageType,
    String? caption,
    int? duration,
  }) async {
    setState(() {
      _isUploading = true;
      _uploadStatusText = 'Uploading $messageType...';
    });

    try {
      final uploadRes = await ApiService().uploadMedia(filePath, duration: duration);
      if (uploadRes.data != null && uploadRes.data['success'] == true) {
        final mediaData = uploadRes.data['data']?['media'];
        final mediaId = mediaData?['id'];

        await ApiService().sendMessage({
          'conversationId': widget.conversation.id,
          'messageType': messageType,
          'messageText': caption,
          'mediaId': mediaId,
          'replyToMessageId': _replyingTo?.id,
        });

        if (mounted) {
          setState(() {
            _replyingTo = null;
          });
        }
        _fetchMessages();
      } else {
        throw Exception(uploadRes.data?['message'] ?? 'Upload failed');
      }
    } catch (e) {
      debugPrint('[ChatRoom] Media upload error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadStatusText = null;
        });
      }
    }
  }

  void _initiateCall(String callType) async {
    final directUser = _conversation.directUser;
    if (directUser == null || directUser.id <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact details are loading...')),
      );
      return;
    }

    try {
      final res = await ApiService().initiateCall(directUser.id, callType);
      if (res.data != null && res.data['success'] == true && mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ActiveCallScreen(
              callId: res.data['data']['callId'] ?? res.data['data']['uuid'],
              targetUser: directUser,
              callType: callType,
              isCaller: true,
            ),
          ),
        );
      } else if (mounted) {
        final msg = res.data?['message'] ?? 'Could not initiate call.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Call failed: ${e.toString()}')),
        );
      }
    }
  }

  String _resolveImageUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return '';
    final trimmed = rawUrl.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final base = AppConstants.baseMediaUrl.endsWith('/')
        ? AppConstants.baseMediaUrl.substring(0, AppConstants.baseMediaUrl.length - 1)
        : AppConstants.baseMediaUrl;
    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$base$path';
  }

  Widget _buildAppBarAvatar(bool isGroup, bool isDark) {
    final rawImage = (_conversation.image != null && _conversation.image!.trim().isNotEmpty)
        ? _conversation.image
        : _conversation.directUser?.profileImage;

    final resolvedUrl = _resolveImageUrl(rawImage);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark ? const Color(0xFF293244) : const Color(0xFFEDE7FF),
              width: 1.5,
            ),
          ),
          child: ClipOval(
            child: resolvedUrl.isNotEmpty
                ? Image.network(
                    resolvedUrl,
                    width: 38,
                    height: 38,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _buildFallbackAvatar(isGroup, isDark),
                  )
                : _buildFallbackAvatar(isGroup, isDark),
          ),
        ),
        if (!isGroup && _conversation.directUser?.isOnline == true)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? const Color(0xFF121827) : Colors.white,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFallbackAvatar(bool isGroup, bool isDark) {
    if (isGroup) {
      return Container(
        color: isDark ? const Color(0xFF293244) : const Color(0xFFEDE7FF),
        child: const Center(
          child: Icon(Icons.groups_rounded, size: 20, color: Color(0xFF6C4DF6)),
        ),
      );
    }

    final name = _conversation.name.trim();
    String initials = 'C';
    if (name.isNotEmpty) {
      final parts = name.split(RegExp(r'\s+'));
      if (parts.length > 1 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else {
        initials = name[0].toUpperCase();
      }
    }

    return Container(
      color: isDark ? const Color(0xFF231D42) : const Color(0xFFEDE7FF),
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF6C4DF6),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    if (SocketService().activeConversationId == widget.conversation.id) {
      SocketService().activeConversationId = null;
    }
    _msgSub?.cancel();
    _deliveredSub?.cancel();
    _readSub?.cancel();
    _typingSub?.cancel();
    SocketService().leaveConversation(widget.conversation.id);
    _audioRecorder?.dispose();
    _textController.dispose();
    _chatSearchController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.trim();
      _searchMatchIndices = [];
      _currentSearchMatchIndex = 0;

      if (_searchQuery.isNotEmpty) {
        for (int i = 0; i < _messages.length; i++) {
          final m = _messages[i];
          final text = (m.messageText ?? '').toLowerCase();
          if (text.contains(_searchQuery.toLowerCase())) {
            _searchMatchIndices.add(i);
          }
        }
      }
    });

    if (_searchMatchIndices.isNotEmpty) {
      _scrollToMatch(_searchMatchIndices.first);
    }
  }

  void _scrollToMatch(int index) {
    if (_scrollController.hasClients) {
      // Estimate offset based on message index
      final targetOffset = (index * 75.0).clamp(0.0, _scrollController.position.maxScrollExtent);
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _handleOverflowAction(ChatOverflowAction action) {
    switch (action) {
      case ChatOverflowAction.newGroup:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
        );
        break;

      case ChatOverflowAction.viewContact:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ViewContactScreen(
              conversation: _conversation,
              isGroup: _conversation.conversationType == 'GROUP',
              onSearchTap: () => setState(() => _isSearching = true),
              onMuteTap: () => _showMuteDialog(),
              onClearChatTap: () => _confirmClearChat(),
            ),
          ),
        ).then((_) => _fetchConversationDetails());
        break;

      case ChatOverflowAction.search:
        setState(() => _isSearching = true);
        break;

      case ChatOverflowAction.mediaLinksDocs:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MediaLinksDocsScreen(conversationId: _conversation.id),
          ),
        );
        break;

      case ChatOverflowAction.muteNotifications:
        _showMuteDialog();
        break;

      case ChatOverflowAction.disappearingMessages:
        DisappearingMessagesDialog.show(
          context,
          conversationId: _conversation.id,
          currentDuration: _conversation.disappearingDuration,
          onDurationChanged: (newDur) {
            setState(() {
              _conversation = _conversation.copyWith(disappearingDuration: newDur);
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(newDur == 'off'
                    ? 'Disappearing messages turned off'
                    : 'New messages will disappear after $newDur'),
              ),
            );
          },
        );
        break;

      case ChatOverflowAction.chatTheme:
        ChatThemeDialog.show(
          context,
          conversationId: _conversation.id,
          currentTheme: _chatTheme,
          onThemeChanged: (newTheme) {
            setState(() {
              _chatTheme = newTheme;
              _conversation = _conversation.copyWith(themePreference: newTheme);
            });
          },
        );
        break;

      case ChatOverflowAction.more:
        MoreSubmenuSheet.show(
          context,
          isGroup: _conversation.conversationType == 'GROUP',
          isBlocked: _isBlocked,
          onAction: (moreAction) => _handleMoreAction(moreAction),
        );
        break;

      default:
        break;
    }
  }

  void _showMuteDialog() {
    MuteNotificationsDialog.show(
      context,
      conversationId: _conversation.id,
      currentMuted: _conversation.isMuted,
      onMuteChanged: (isMuted) {
        setState(() {
          _conversation = _conversation.copyWith(isMuted: isMuted);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isMuted ? 'Notifications muted' : 'Notifications unmuted')),
        );
      },
    );
  }

  void _confirmClearChat() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear this chat?'),
        content: const Text('Messages will be removed from your chat history. They will not be deleted for other participants.'),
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
                await ApiService().clearChat(_conversation.id);
                setState(() => _messages = []);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Chat cleared')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to clear chat: $e')),
                  );
                }
              }
            },
            child: const Text('Clear chat', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _handleMoreAction(MoreActionType action) async {
    switch (action) {
      case MoreActionType.exportChat:
        _exportChat();
        break;

      case MoreActionType.clearChat:
        _confirmClearChat();
        break;

      case MoreActionType.report:
        _showReportDialog();
        break;

      case MoreActionType.blockContact:
        _toggleBlockContact();
        break;

      case MoreActionType.addShortcut:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Shortcut added for ${_conversation.name}')),
        );
        break;
    }
  }

  void _exportChat() {
    final buffer = StringBuffer();
    buffer.writeln('Chat history with ${_conversation.name}');
    buffer.writeln('Exported on ${DateTime.now()}\n');
    for (final m in _messages) {
      final timeStr = m.createdAt.toIso8601String();
      buffer.writeln('[$timeStr] ${m.senderName}: ${m.messageText ?? '[${m.messageType}]'}');
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Export Chat'),
        content: SizedBox(
          width: double.maxFinite,
          height: 250,
          child: SingleChildScrollView(
            child: SelectableText(
              buffer.toString(),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chat history ready to copy/share')),
              );
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showReportDialog() {
    final directUser = _conversation.directUser;
    final reportedUserId = directUser?.id ?? 0;
    String selectedReason = 'Spam';
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Report ${_conversation.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select a reason for this report:', style: TextStyle(fontSize: 13)),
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
                  hintText: 'Additional details (optional)...',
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
                      const SnackBar(content: Text('Report submitted for review. Thank you.')),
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

  void _toggleBlockContact() async {
    if (_conversation.conversationType == 'GROUP' || _conversation.directUser == null) return;
    final targetId = _conversation.directUser!.id;
    final targetName = _conversation.name;

    if (_isBlocked) {
      try {
        await ApiService().unblockUser(targetId);
        setState(() => _isBlocked = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Unblocked $targetName')),
          );
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } else {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Block $targetName?'),
          content: const Text('Blocked contacts will no longer be able to call you or send you messages.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Block', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );

      if (confirm == true) {
        try {
          await ApiService().blockUser(targetId);
          setState(() => _isBlocked = true);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Blocked $targetName')),
            );
          }
        } catch (e) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUser = ref.read(authProvider).user;
    final isGroup = _conversation.conversationType == 'GROUP';

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF64748B);
    final primaryColor = theme.colorScheme.primary;

    // Determine background color based on theme
    Color chatBgColor = isDark ? const Color(0xFF0B0F19) : const Color(0xFFF1F5F9);
    if (_chatTheme == 'light') {
      chatBgColor = const Color(0xFFFFFFFF);
    } else if (_chatTheme == 'dark') {
      chatBgColor = const Color(0xFF0F172A);
    } else if (_chatTheme == 'midnight') {
      chatBgColor = const Color(0xFF0B0F19);
    } else if (_chatTheme == 'doodle') {
      chatBgColor = const Color(0xFFEDE9FE);
    }

    return Scaffold(
      backgroundColor: chatBgColor,
      appBar: _isSearching
          ? AppBar(
              backgroundColor: theme.colorScheme.surface,
              elevation: 0.5,
              scrolledUnderElevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_rounded, color: textMain),
                onPressed: () {
                  setState(() {
                    _isSearching = false;
                    _searchQuery = '';
                    _searchMatchIndices = [];
                    _currentSearchMatchIndex = 0;
                    _chatSearchController.clear();
                  });
                },
              ),
              title: TextField(
                controller: _chatSearchController,
                autofocus: true,
                onChanged: _onSearchChanged,
                style: TextStyle(color: textMain, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Search...',
                  hintStyle: TextStyle(color: textSecondary, fontSize: 16),
                  border: InputBorder.none,
                ),
              ),
              actions: [
                if (_searchMatchIndices.isNotEmpty) ...[
                  Center(
                    child: Text(
                      '${_currentSearchMatchIndex + 1}/${_searchMatchIndices.length}',
                      style: TextStyle(fontSize: 13, color: textSecondary, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.keyboard_arrow_up_rounded, color: textMain),
                    onPressed: () {
                      if (_searchMatchIndices.isNotEmpty) {
                        setState(() {
                          _currentSearchMatchIndex = (_currentSearchMatchIndex - 1 + _searchMatchIndices.length) %
                              _searchMatchIndices.length;
                        });
                        _scrollToMatch(_searchMatchIndices[_currentSearchMatchIndex]);
                      }
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.keyboard_arrow_down_rounded, color: textMain),
                    onPressed: () {
                      if (_searchMatchIndices.isNotEmpty) {
                        setState(() {
                          _currentSearchMatchIndex =
                              (_currentSearchMatchIndex + 1) % _searchMatchIndices.length;
                        });
                        _scrollToMatch(_searchMatchIndices[_currentSearchMatchIndex]);
                      }
                    },
                  ),
                ],
                IconButton(
                  icon: Icon(Icons.close_rounded, color: textMain),
                  onPressed: () {
                    setState(() {
                      _isSearching = false;
                      _searchQuery = '';
                      _searchMatchIndices = [];
                      _currentSearchMatchIndex = 0;
                      _chatSearchController.clear();
                    });
                  },
                ),
              ],
            )
          : AppBar(
              titleSpacing: 0,
              backgroundColor: theme.colorScheme.surface,
              elevation: 0.5,
              scrolledUnderElevation: 0,
              title: GestureDetector(
                onTap: () {
                  _handleOverflowAction(ChatOverflowAction.viewContact);
                },
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    _buildAppBarAvatar(isGroup, isDark),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _conversation.name,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textMain),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            _isTyping
                                ? '$_typingUser is typing...'
                                : (!isGroup && _conversation.directUser?.isOnline == true
                                    ? 'Online'
                                    : 'Offline'),
                            style: TextStyle(
                              fontSize: 11,
                              color: _isTyping ? primaryColor : textSecondary,
                              fontWeight: _isTyping ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                if (!isGroup) ...[
                  IconButton(
                    icon: Icon(Icons.call_rounded, color: textMain),
                    onPressed: () => _initiateCall('VOICE'),
                  ),
                  IconButton(
                    icon: Icon(Icons.videocam_rounded, color: textMain),
                    onPressed: () => _initiateCall('VIDEO'),
                  ),
                ],
                ChatOptionsMenu(
                  isGroup: isGroup,
                  isMuted: _conversation.isMuted,
                  isBlocked: _isBlocked,
                  onSelected: _handleOverflowAction,
                ),
              ],
            ),
      body: Column(
        children: [
          // Messages List wrapped with tap to close emoji keyboard
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (_showEmojiPicker) setState(() => _showEmojiPicker = false);
                FocusScope.of(context).unfocus();
              },
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
                  : RefreshIndicator(
                      onRefresh: () => _fetchMessages(isPullToRefresh: true),
                      color: const Color(0xFF6366F1),
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final isMe = msg.senderId == myUser?.id;
                          final showDateSeparator = index == 0 ||
                              !DateSeparator.isSameCalendarDay(
                                _messages[index - 1].createdAt,
                                msg.createdAt,
                              );
                          final bubble = MessageBubble(
                            message: msg,
                            isMe: isMe,
                            searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
                            onReply: (m) => setState(() => _replyingTo = m),
                            onEdit: (m) {
                              setState(() {
                                _editingMessage = m;
                                _textController.text = m.messageText ?? '';
                              });
                            },
                            onDelete: (m) async {
                              await ApiService().deleteMessage(m.id);
                              _fetchMessages();
                            },
                            onCallBack: () {
                              final isVideo = (msg.messageText ?? '').toLowerCase().contains('video');
                              _initiateCall(isVideo ? 'VIDEO' : 'VOICE');
                            },
                            onReact: (m, emoji) async {
                              await ApiService().reactToMessage(m.id, emoji);
                              _fetchMessages();
                            },
                          );
                          if (!showDateSeparator) return bubble;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DateSeparator(date: msg.createdAt),
                              bubble,
                            ],
                          );
                        },
                      ),
                    ),
            ),
          ),

          // Replying or Editing indicator banner
          if (_replyingTo != null || _editingMessage != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: theme.colorScheme.surface,
              child: Row(
                children: [
                  Icon(
                    _editingMessage != null ? Icons.edit_rounded : Icons.reply_rounded,
                    size: 18,
                    color: primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _editingMessage != null
                          ? 'Editing: ${_editingMessage!.messageText}'
                          : 'Replying to ${_replyingTo!.senderName}: ${_replyingTo!.messageText ?? _replyingTo!.messageType}',
                      style: TextStyle(fontSize: 12, color: textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, size: 18, color: textSecondary),
                    onPressed: () {
                      setState(() {
                        _replyingTo = null;
                        _editingMessage = null;
                        _textController.clear();
                      });
                    },
                  ),
                ],
              ),
            ),

          // Uploading progress banner
          if (_isUploading)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: const Color(0xFF6C4DF6),
              child: Row(
                children: [
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _uploadStatusText ?? 'Uploading media...',
                    style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

          // Bottom Input Composer / Voice Recording Bar
          SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isRecording)
                  VoiceRecordingBar(
                    onCancel: _cancelVoiceRecording,
                    onSend: _sendVoiceRecording,
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    color: theme.colorScheme.surface,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Message input box containing [ 😀 ] [ Type a message... ] [ 📎 ]
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF202127) : const Color(0xFFF5F3FF),
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(
                                color: isDark ? const Color(0xFF2D2E36) : const Color(0xFFEDE7FF),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                // Left: Emoji button [ 😀 ]
                                IconButton(
                                  icon: Icon(
                                    _showEmojiPicker
                                        ? Icons.keyboard_rounded
                                        : Icons.sentiment_satisfied_alt_rounded,
                                    color: primaryColor,
                                    size: 24,
                                  ),
                                  onPressed: _toggleEmojiPicker,
                                  splashRadius: 20,
                                ),

                                // Center: Expanding Multiline TextField
                                Expanded(
                                  child: TextField(
                                    focusNode: _focusNode,
                                    controller: _textController,
                                    minLines: 1,
                                    maxLines: 5,
                                    cursorColor: primaryColor,
                                    textAlignVertical: TextAlignVertical.center,
                                    style: TextStyle(
                                      color: isDark ? Colors.white : textMain,
                                      fontSize: 15,
                                      height: 1.3,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Type a message...',
                                      hintStyle: TextStyle(
                                        color: isDark
                                            ? const Color(0xFF8E929B)
                                            : const Color(0xFF94A3B8),
                                        fontSize: 15,
                                      ),
                                      filled: false,
                                      fillColor: Colors.transparent,
                                      isDense: true,
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      errorBorder: InputBorder.none,
                                      disabledBorder: InputBorder.none,
                                      contentPadding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 4,
                                      ),
                                    ),
                                    onTap: () {
                                      if (_showEmojiPicker) {
                                        setState(() => _showEmojiPicker = false);
                                      }
                                    },
                                    onChanged: (v) {
                                      setState(() {});
                                      SocketService().sendTyping(
                                        widget.conversation.id,
                                        v.trim().isNotEmpty,
                                        myUser?.username ?? '',
                                      );
                                    },
                                    onSubmitted: (_) => _sendMessage(),
                                  ),
                                ),

                                // Right: Attachment button [ 📎 ]
                                IconButton(
                                  icon: Icon(
                                    Icons.attach_file_rounded,
                                    color: primaryColor,
                                    size: 24,
                                  ),
                                  onPressed: _openAttachmentSheet,
                                  splashRadius: 20,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 6),

                        // Far Right: Dynamic Action Button [ 🎤 / ➤ ]
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: primaryColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withValues(alpha: 0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                            child: _textController.text.trim().isNotEmpty
                                ? IconButton(
                                    key: const ValueKey('send_btn'),
                                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                                    onPressed: _sendMessage,
                                    splashRadius: 22,
                                  )
                                : IconButton(
                                    key: const ValueKey('mic_btn'),
                                    icon: const Icon(Icons.mic_rounded, color: Colors.white, size: 22),
                                    onPressed: _startVoiceRecording,
                                    splashRadius: 22,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Emoji picker panel
                if (_showEmojiPicker)
                  EmojiPickerPanel(
                    onEmojiSelected: _onEmojiSelected,
                    onBackspace: _onEmojiBackspace,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
