import 'dart:async';
import 'dart:convert';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;

  IO.Socket? socket;
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  // Active conversation ID tracking (null when not inside a specific chat)
  int? activeConversationId;
  // Current logged in user ID
  int? currentUserId;

  // Stream Controllers for live events
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get onMessageNew => _messageController.stream;

  final _messageDeliveredController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get onMessageDelivered => _messageDeliveredController.stream;

  final _messageReadController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get onMessageRead => _messageReadController.stream;

  final _typingController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get onTyping => _typingController.stream;

  final _presenceController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get onPresence => _presenceController.stream;

  final _callController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get onCallEvent => _callController.stream;

  SocketService._internal();

  Future<void> connect() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyAccessToken);
    if (token == null) return;

    final userDataStr = prefs.getString(AppConstants.keyUserData);
    if (userDataStr != null) {
      try {
        final userData = jsonDecode(userDataStr);
        currentUserId = userData['id'] is int ? userData['id'] : int.tryParse(userData['id']?.toString() ?? '');
      } catch (_) {}
    }

    if (socket != null && socket!.connected) {
      return;
    }

    socket = IO.io(
      AppConstants.socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .enableReconnection()
          .setAuth({'token': token})
          .build(),
    );

    socket!.onConnect((_) {
      _isConnected = true;
      print('[Socket.IO] Connected successfully');
    });

    socket!.onDisconnect((_) {
      _isConnected = false;
      print('[Socket.IO] Disconnected');
    });

    socket!.on('message:new', (data) {
      final mapData = Map<String, dynamic>.from(data);
      _messageController.add(mapData);

      // Only auto-emit delivered receipt if this is an incoming message from someone else
      final senderId = mapData['senderId'] is int ? mapData['senderId'] : int.tryParse(mapData['senderId']?.toString() ?? '');
      final msgId = mapData['id'] is int ? mapData['id'] : int.tryParse(mapData['id']?.toString() ?? '');
      final convId = mapData['conversationId'] is int ? mapData['conversationId'] : int.tryParse(mapData['conversationId']?.toString() ?? '');
      
      if (msgId != null && convId != null) {
        if (currentUserId == null || senderId != currentUserId) {
          markDelivered(msgId, convId);
        }
      }
    });

    socket!.on('message:delivered', (data) {
      _messageDeliveredController.add(Map<String, dynamic>.from(data));
    });

    socket!.on('message:read', (data) {
      _messageReadController.add(Map<String, dynamic>.from(data));
    });

    socket!.on('typing:start', (data) {
      _typingController.add({'isTyping': true, ...Map<String, dynamic>.from(data)});
    });

    socket!.on('typing:stop', (data) {
      _typingController.add({'isTyping': false, ...Map<String, dynamic>.from(data)});
    });

    socket!.on('user:online', (data) {
      _presenceController.add({'isOnline': true, ...Map<String, dynamic>.from(data)});
    });

    socket!.on('user:offline', (data) {
      _presenceController.add({'isOnline': false, ...Map<String, dynamic>.from(data)});
    });

    // WebRTC call events
    socket!.on('call:incoming', (data) {
      _callController.add({'type': 'incoming', ...Map<String, dynamic>.from(data)});
    });

    socket!.on('call:answered', (data) {
      _callController.add({'type': 'answered', ...Map<String, dynamic>.from(data)});
    });

    socket!.on('call:ice-candidate', (data) {
      _callController.add({'type': 'ice-candidate', ...Map<String, dynamic>.from(data)});
    });

    socket!.on('call:rejected', (data) {
      _callController.add({'type': 'rejected', ...Map<String, dynamic>.from(data)});
    });

    socket!.on('call:busy', (data) {
      _callController.add({'type': 'busy', ...Map<String, dynamic>.from(data)});
    });

    socket!.on('call:cancelled', (data) {
      _callController.add({'type': 'cancelled', ...Map<String, dynamic>.from(data)});
    });

    socket!.on('call:timeout', (data) {
      _callController.add({'type': 'timeout', ...Map<String, dynamic>.from(data)});
    });

    socket!.on('call:ended', (data) {
      _callController.add({'type': 'ended', ...Map<String, dynamic>.from(data)});
    });

    socket!.on('call:error', (data) {
      _callController.add({'type': 'error', ...Map<String, dynamic>.from(data)});
    });

    socket!.on('call:blocked', (data) {
      _callController.add({'type': 'blocked', ...Map<String, dynamic>.from(data)});
    });
  }

  void joinConversation(int conversationId) {
    socket?.emit('conversation:join', conversationId);
  }

  void leaveConversation(int conversationId) {
    socket?.emit('conversation:leave', conversationId);
  }

  bool _allowTyping = true;
  void setTypingVisibility(bool allow) {
    _allowTyping = allow;
  }

  void sendTyping(int conversationId, bool isTyping, String username) {
    if (!_allowTyping && isTyping) return;
    if (isTyping) {
      socket?.emit('typing:start', {'conversationId': conversationId, 'username': username});
    } else {
      socket?.emit('typing:stop', {'conversationId': conversationId});
    }
  }


  void markDelivered(int messageId, int conversationId) {
    socket?.emit('message:delivered', {'messageId': messageId, 'conversationId': conversationId});
  }

  void markRead(int conversationId, List<int> messageIds) {
    socket?.emit('message:read', {'conversationId': conversationId, 'messageIds': messageIds});
  }

  void on(String event, Function(dynamic) handler) {
    socket?.on(event, handler);
  }

  void off(String event, [Function(dynamic)? handler]) {
    socket?.off(event, handler);
  }

  void disconnect() {
    socket?.disconnect();
    socket?.dispose();
    socket = null;
    _isConnected = false;
  }
}
