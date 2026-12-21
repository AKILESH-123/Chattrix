class MessageModel {
  final int id;
  final String uuid;
  final int conversationId;
  final int senderId;
  final String senderName;
  final String senderUsername;
  final String? senderImage;
  final String messageType; // TEXT, IMAGE, VIDEO, AUDIO, DOCUMENT, LOCATION, CONTACT
  final String? messageText;
  final MediaMetadata? media;
  final ReplyMetadata? replyTo;
  final LocationMetadata? location;
  final ContactMetadata? contact;
  final String status; // SENT, DELIVERED, READ
  final bool isEdited;
  final bool isDeleted;
  final List<MessageReaction> reactions;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.uuid,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.senderUsername,
    this.senderImage,
    required this.messageType,
    this.messageText,
    this.media,
    this.replyTo,
    this.location,
    this.contact,
    required this.status,
    this.isEdited = false,
    this.isDeleted = false,
    this.reactions = const [],
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    var rawReactions = json['reactions'];
    List<MessageReaction> reactionsList = [];
    if (rawReactions is List) {
      reactionsList = rawReactions.map((r) => MessageReaction.fromJson(r)).toList();
    }

    return MessageModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      uuid: json['uuid'] ?? '',
      conversationId: json['conversationId'] is int ? json['conversationId'] : int.parse(json['conversationId'].toString()),
      senderId: json['senderId'] is int ? json['senderId'] : int.parse(json['senderId'].toString()),
      senderName: json['senderName'] ?? 'User',
      senderUsername: json['senderUsername'] ?? '',
      senderImage: json['senderImage'],
      messageType: json['messageType'] ?? 'TEXT',
      messageText: json['messageText'],
      media: json['media'] != null ? MediaMetadata.fromJson(json['media']) : null,
      replyTo: json['replyTo'] != null && json['replyTo'] is Map ? ReplyMetadata.fromJson(json['replyTo']) : null,
      location: json['location'] != null ? LocationMetadata.fromJson(json['location']) : null,
      contact: json['contact'] != null ? ContactMetadata.fromJson(json['contact']) : null,
      status: json['status'] ?? 'SENT',
      isEdited: json['isEdited'] == true,
      isDeleted: json['isDeleted'] == true,
      reactions: reactionsList,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toUtc().toIso8601String()).toLocal(),
    );
  }

  MessageModel copyWith({
    int? id,
    String? uuid,
    int? conversationId,
    int? senderId,
    String? senderName,
    String? senderUsername,
    String? senderImage,
    String? messageType,
    String? messageText,
    MediaMetadata? media,
    ReplyMetadata? replyTo,
    LocationMetadata? location,
    ContactMetadata? contact,
    String? status,
    bool? isEdited,
    bool? isDeleted,
    List<MessageReaction>? reactions,
    DateTime? createdAt,
  }) {
    return MessageModel(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderUsername: senderUsername ?? this.senderUsername,
      senderImage: senderImage ?? this.senderImage,
      messageType: messageType ?? this.messageType,
      messageText: messageText ?? this.messageText,
      media: media ?? this.media,
      replyTo: replyTo ?? this.replyTo,
      location: location ?? this.location,
      contact: contact ?? this.contact,
      status: status ?? this.status,
      isEdited: isEdited ?? this.isEdited,
      isDeleted: isDeleted ?? this.isDeleted,
      reactions: reactions ?? this.reactions,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class MediaMetadata {
  final int id;
  final String fileName;
  final String originalName;
  final String mimeType;
  final int fileSize;
  final String url;
  final String? thumbnailUrl;
  final int? duration;

  MediaMetadata({
    required this.id,
    required this.fileName,
    required this.originalName,
    required this.mimeType,
    required this.fileSize,
    required this.url,
    this.thumbnailUrl,
    this.duration,
  });

  factory MediaMetadata.fromJson(Map<String, dynamic> json) {
    return MediaMetadata(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      fileName: json['fileName'] ?? '',
      originalName: json['originalName'] ?? '',
      mimeType: json['mimeType'] ?? '',
      fileSize: json['fileSize'] is int ? json['fileSize'] : int.tryParse(json['fileSize']?.toString() ?? '0') ?? 0,
      url: json['url'] ?? '',
      thumbnailUrl: json['thumbnailUrl'],
      duration: json['duration'] != null ? int.tryParse(json['duration'].toString()) : null,
    );
  }
}

class ReplyMetadata {
  final int id;
  final String? text;
  final String type;
  final String senderName;

  ReplyMetadata({
    required this.id,
    this.text,
    required this.type,
    required this.senderName,
  });

  factory ReplyMetadata.fromJson(Map<String, dynamic> json) {
    return ReplyMetadata(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      text: json['text'],
      type: json['type'] ?? 'TEXT',
      senderName: json['senderName'] ?? 'User',
    );
  }
}

class LocationMetadata {
  final double latitude;
  final double longitude;
  final String? name;

  LocationMetadata({
    required this.latitude,
    required this.longitude,
    this.name,
  });

  factory LocationMetadata.fromJson(Map<String, dynamic> json) {
    return LocationMetadata(
      latitude: double.parse(json['latitude'].toString()),
      longitude: double.parse(json['longitude'].toString()),
      name: json['name'],
    );
  }
}

class ContactMetadata {
  final String name;
  final String? phone;

  ContactMetadata({required this.name, this.phone});

  factory ContactMetadata.fromJson(Map<String, dynamic> json) {
    return ContactMetadata(
      name: json['name'] ?? '',
      phone: json['phone'],
    );
  }
}

class MessageReaction {
  final String reaction;
  final int userId;

  MessageReaction({required this.reaction, required this.userId});

  factory MessageReaction.fromJson(Map<String, dynamic> json) {
    return MessageReaction(
      reaction: json['reaction'] ?? '',
      userId: json['userId'] is int ? json['userId'] : int.parse(json['userId'].toString()),
    );
  }
}
