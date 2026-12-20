import 'user_model.dart';

class CallModel {
  final int id;
  final String? uuid;
  final String callType; // 'VOICE' or 'VIDEO'
  final String status; // 'COMPLETED', 'MISSED', 'DECLINED', 'CANCELLED', 'FAILED'
  final String direction; // 'INCOMING' or 'OUTGOING'
  final int duration; // in seconds
  final DateTime startedAt;
  final DateTime? answeredAt;
  final DateTime? endedAt;
  final int? callerId;
  final String? callerEmail;
  final String callerName;
  final String? callerUsername;
  final String? callerImage;
  final int? otherUserId;
  final String? otherEmail;
  final String otherName;
  final String? otherUsername;
  final String? otherImage;
  final bool isGroupCall;
  final bool isOnline;

  CallModel({
    required this.id,
    this.uuid,
    required this.callType,
    required this.status,
    required this.direction,
    this.duration = 0,
    required this.startedAt,
    this.answeredAt,
    this.endedAt,
    this.callerId,
    this.callerEmail,
    required this.callerName,
    this.callerUsername,
    this.callerImage,
    this.otherUserId,
    this.otherEmail,
    required this.otherName,
    this.otherUsername,
    this.otherImage,
    this.isGroupCall = false,
    this.isOnline = false,
  });

  bool get isOutgoing => direction == 'OUTGOING';
  bool get isMissed => status == 'MISSED' || status == 'TIMEOUT';
  bool get isVideo => callType == 'VIDEO';

  String get displayName => isOutgoing ? otherName : callerName;
  String? get displayImage => isOutgoing ? otherImage : callerImage;
  String? get displayUsername => isOutgoing ? otherUsername : callerUsername;
  String? get displayEmail => isOutgoing ? otherEmail : callerEmail;
  int? get targetUserId => isOutgoing ? otherUserId : callerId;

  UserModel toUserModel() {
    return UserModel(
      id: targetUserId ?? 0,
      uuid: uuid ?? '',
      email: displayEmail ?? '@chattrix.app',
      role: 'USER',
      fullName: displayName,
      username: displayUsername,
      profileImage: displayImage,
      isOnline: isOnline,
    );
  }

  factory CallModel.fromJson(Map<String, dynamic> json) {
    return CallModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      uuid: json['uuid']?.toString(),
      callType: (json['call_type'] ?? json['callType'] ?? 'VOICE').toString().toUpperCase(),
      status: (json['status'] ?? 'COMPLETED').toString().toUpperCase(),
      direction: (json['direction'] ?? 'OUTGOING').toString().toUpperCase(),
      duration: json['duration'] is int
          ? json['duration']
          : int.tryParse(json['duration']?.toString() ?? '0') ?? 0,
      startedAt: json['started_at'] != null
          ? DateTime.tryParse(json['started_at'].toString()) ?? DateTime.now()
          : (json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
              : DateTime.now()),
      answeredAt: json['answered_at'] != null ? DateTime.tryParse(json['answered_at'].toString()) : null,
      endedAt: json['ended_at'] != null ? DateTime.tryParse(json['ended_at'].toString()) : null,
      callerId: json['caller_id'] is int
          ? json['caller_id']
          : int.tryParse(json['caller_id']?.toString() ?? ''),
      callerEmail: json['caller_email']?.toString(),
      callerName: json['caller_name']?.toString() ?? 'User',
      callerUsername: json['caller_username']?.toString(),
      callerImage: json['caller_image']?.toString(),
      otherUserId: json['other_user_id'] is int
          ? json['other_user_id']
          : int.tryParse(json['other_user_id']?.toString() ?? ''),
      otherEmail: json['other_email']?.toString(),
      otherName: json['other_name']?.toString() ?? 'User',
      otherUsername: json['other_username']?.toString(),
      otherImage: json['other_image']?.toString(),
      isGroupCall: json['is_group_call'] == true || json['isGroupCall'] == true,
      isOnline: json['is_online'] == true || json['isOnline'] == true,
    );
  }
}
