class UserModel {
  final int id;
  final String uuid;
  final String email;
  final String role;
  final String? fullName;
  final String? username;
  final String? phoneNumber;
  final String? profileImage;
  final String? about;
  final bool isOnline;
  final DateTime? lastSeen;

  UserModel({
    required this.id,
    required this.uuid,
    required this.email,
    required this.role,
    this.fullName,
    this.username,
    this.phoneNumber,
    this.profileImage,
    this.about,
    this.isOnline = false,
    this.lastSeen,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      uuid: json['uuid'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'USER',
      fullName: json['fullName'] ?? json['full_name'],
      username: json['username'],
      phoneNumber: json['phoneNumber'] ?? json['phone_number'],
      profileImage: json['profileImage'] ?? json['profile_image'],
      about: json['about'],
      isOnline: json['isOnline'] == true || json['is_online'] == 1 || json['is_online'] == true,
      lastSeen: json['lastSeen'] != null 
          ? DateTime.tryParse(json['lastSeen'].toString()) 
          : (json['last_seen'] != null ? DateTime.tryParse(json['last_seen'].toString()) : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uuid': uuid,
      'email': email,
      'role': role,
      'fullName': fullName,
      'username': username,
      'phoneNumber': phoneNumber,
      'profileImage': profileImage,
      'about': about,
      'isOnline': isOnline,
      'lastSeen': lastSeen?.toIso8601String(),
    };
  }

  String get lastSeenText {
    if (lastSeen == null) return 'Offline';
    final diff = DateTime.now().difference(lastSeen!);
    if (diff.inMinutes < 1) return 'Last seen just now';
    if (diff.inMinutes < 60) return 'Last seen ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Last seen ${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Last seen yesterday';
    return 'Last seen ${diff.inDays}d ago';
  }
}
