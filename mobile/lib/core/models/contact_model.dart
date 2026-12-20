class ContactModel {
  final int id;
  final int userId;
  final String? uuid;
  final String email;
  final String fullName;
  final String? username;
  final String? phoneNumber;
  final String? profilePhoto;
  final String? profileImage;
  final String? bio;
  final String? about;
  final String? onlineStatus;
  final bool isOnline;
  final DateTime? lastSeen;
  final String relationshipStatus; // 'ACCEPTED', 'PENDING', 'BLOCKED'
  final int? requestId; // For requests tab
  final bool isIncomingRequest;
  final bool isBlocked;

  ContactModel({
    required this.id,
    this.userId = 0,
    this.uuid,
    required this.email,
    required this.fullName,
    this.username,
    this.phoneNumber,
    this.profilePhoto,
    this.profileImage,
    this.bio,
    this.about,
    this.onlineStatus,
    bool? isOnline,
    this.lastSeen,
    this.relationshipStatus = 'ACCEPTED',
    this.requestId,
    this.isIncomingRequest = false,
    this.isBlocked = false,
  })  : isOnline = isOnline ?? (onlineStatus == 'ONLINE'),
        profilePhotoResolved = profilePhoto ?? profileImage,
        bioResolved = bio ?? about;

  final String? profilePhotoResolved;
  final String? bioResolved;

  String get displayUsername {
    if (username != null && username!.isNotEmpty) {
      return username!.startsWith('@') ? username! : '@$username';
    }
    return email.isNotEmpty ? email.split('@').first : '';
  }

  String get lastSeenText {
    if (lastSeen == null) return 'Offline';
    final diff = DateTime.now().difference(lastSeen!);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return 'Last seen ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Last seen ${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Last seen yesterday';
    return 'Last seen ${diff.inDays}d ago';
  }

  ContactModel copyWith({
    int? id,
    int? userId,
    String? uuid,
    String? email,
    String? fullName,
    String? username,
    String? phoneNumber,
    String? profilePhoto,
    String? profileImage,
    String? bio,
    String? about,
    String? onlineStatus,
    bool? isOnline,
    DateTime? lastSeen,
    String? relationshipStatus,
    int? requestId,
    bool? isIncomingRequest,
    bool? isBlocked,
  }) {
    return ContactModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      uuid: uuid ?? this.uuid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      profileImage: profileImage ?? this.profileImage,
      bio: bio ?? this.bio,
      about: about ?? this.about,
      onlineStatus: onlineStatus ?? this.onlineStatus,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      relationshipStatus: relationshipStatus ?? this.relationshipStatus,
      requestId: requestId ?? this.requestId,
      isIncomingRequest: isIncomingRequest ?? this.isIncomingRequest,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    final status = (json['status'] ?? json['relationshipStatus'] ?? 'ACCEPTED').toString().toUpperCase();
    final bool isOnlineVal = json['is_online'] == true ||
        json['isOnline'] == true ||
        json['is_online'] == 1 ||
        json['online_status'] == 'ONLINE';

    final photo = json['profile_image']?.toString() ?? json['profilePhoto']?.toString();
    final aboutText = json['about']?.toString() ?? json['bio']?.toString();

    return ContactModel(
      id: json['contact_id'] is int
          ? json['contact_id']
          : (json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0),
      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      uuid: json['uuid']?.toString(),
      email: json['email']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? json['fullName']?.toString() ?? 'Chattrix User',
      username: json['username']?.toString(),
      phoneNumber: json['phone_number']?.toString() ?? json['phoneNumber']?.toString(),
      profilePhoto: photo,
      profileImage: photo,
      bio: aboutText,
      about: aboutText,
      onlineStatus: isOnlineVal ? 'ONLINE' : 'OFFLINE',
      isOnline: isOnlineVal,
      lastSeen: json['last_seen'] != null ? DateTime.tryParse(json['last_seen'].toString()) : null,
      relationshipStatus: status,
      requestId: json['request_id'] is int
          ? json['request_id']
          : int.tryParse(json['request_id']?.toString() ?? ''),
      isIncomingRequest: json['is_incoming'] == true,
      isBlocked: status == 'BLOCKED',
    );
  }
}
