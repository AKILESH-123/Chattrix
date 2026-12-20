import 'user_model.dart';

class ConversationModel {
  final int id;
  final String uuid;
  final String conversationType; // 'DIRECT' or 'GROUP'
  final String name;
  final String? image;
  final String myRole;
  final bool isMuted;
  final bool isPinned;
  final bool isArchived;
  final bool isFavorite;
  final bool isVerified;
  final String disappearingDuration;
  final String themePreference;
  final int unreadCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final MessagePreviewModel? lastMessage;
  final UserModel? directUser;

  ConversationModel({
    required this.id,
    required this.uuid,
    required this.conversationType,
    required this.name,
    this.image,
    this.myRole = 'MEMBER',
    this.isMuted = false,
    this.isPinned = false,
    this.isArchived = false,
    this.isFavorite = false,
    this.isVerified = false,
    this.disappearingDuration = 'off',
    this.themePreference = 'default',
    this.unreadCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.lastMessage,
    this.directUser,
  });

  ConversationModel copyWith({
    int? id,
    String? uuid,
    String? conversationType,
    String? name,
    String? image,
    String? myRole,
    bool? isMuted,
    bool? isPinned,
    bool? isArchived,
    bool? isFavorite,
    bool? isVerified,
    String? disappearingDuration,
    String? themePreference,
    int? unreadCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    MessagePreviewModel? lastMessage,
    UserModel? directUser,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      conversationType: conversationType ?? this.conversationType,
      name: name ?? this.name,
      image: image ?? this.image,
      myRole: myRole ?? this.myRole,
      isMuted: isMuted ?? this.isMuted,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      isFavorite: isFavorite ?? this.isFavorite,
      isVerified: isVerified ?? this.isVerified,
      disappearingDuration: disappearingDuration ?? this.disappearingDuration,
      themePreference: themePreference ?? this.themePreference,
      unreadCount: unreadCount ?? this.unreadCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastMessage: lastMessage ?? this.lastMessage,
      directUser: directUser ?? this.directUser,
    );
  }

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      uuid: json['uuid'] ?? '',
      conversationType: json['conversationType'] ?? json['conversation_type'] ?? 'DIRECT',
      name: json['name'] ?? 'Chat',
      image: json['image'] ?? json['group_image'],
      myRole: json['myRole'] ?? json['my_role'] ?? 'MEMBER',
      isMuted: json['isMuted'] == true || json['is_muted'] == 1,
      isPinned: json['isPinned'] == true || json['is_pinned'] == 1,
      isArchived: json['isArchived'] == true || json['is_archived'] == 1,
      isFavorite: json['isFavorite'] == true || json['is_favorite'] == 1,
      isVerified: json['isVerified'] == true || json['is_verified'] == 1,
      disappearingDuration: json['disappearingDuration'] ?? json['disappearing_duration'] ?? 'off',
      themePreference: json['themePreference'] ?? json['theme_preference'] ?? 'default',
      unreadCount: json['unreadCount'] is int
          ? json['unreadCount']
          : int.tryParse(json['unreadCount']?.toString() ?? '0') ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? json['updated_at'] ?? DateTime.now().toIso8601String()),
      lastMessage: json['lastMessage'] != null
          ? MessagePreviewModel.fromJson(json['lastMessage'])
          : null,
      directUser: json['directUser'] != null
          ? UserModel.fromJson(json['directUser'])
          : null,
    );
  }
}

class MessagePreviewModel {
  final int id;
  final String type;
  final String? text;
  final int senderId;
  final String? senderName;
  final String status;
  final DateTime createdAt;

  MessagePreviewModel({
    required this.id,
    required this.type,
    this.text,
    required this.senderId,
    this.senderName,
    required this.status,
    required this.createdAt,
  });

  factory MessagePreviewModel.fromJson(Map<String, dynamic> json) {
    return MessagePreviewModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      type: json['type'] ?? 'TEXT',
      text: json['text'],
      senderId: json['senderId'] is int
          ? json['senderId']
          : int.parse(json['senderId'].toString()),
      senderName: json['senderName'] ?? json['sender_name'],
      status: json['status'] ?? 'SENT',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  MessagePreviewModel copyWith({
    int? id,
    String? type,
    String? text,
    int? senderId,
    String? senderName,
    String? status,
    DateTime? createdAt,
  }) {
    return MessagePreviewModel(
      id: id ?? this.id,
      type: type ?? this.type,
      text: text ?? this.text,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
