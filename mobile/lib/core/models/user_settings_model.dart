class UserSettingsModel {
  final int? id;
  final int? userId;
  final String privacyLastSeen; // 'EVERYONE', 'MY_CONTACTS', 'NOBODY'
  final String privacyOnlineStatus;
  final String privacyProfilePhoto;
  final String privacyAbout;
  final bool readReceipts;
  final bool typingIndicators;
  final bool notificationsMessages;
  final bool notificationsCalls;
  final bool notificationsGroups;
  final String notificationSound;
  final bool notificationVibrate;
  final bool enterIsSend;
  final bool mediaAutoDownloadWifi;
  final bool mediaAutoDownloadCellular;
  final String themeMode; // 'LIGHT', 'DARK', 'SYSTEM'
  final String language;

  UserSettingsModel({
    this.id,
    this.userId,
    this.privacyLastSeen = 'EVERYONE',
    this.privacyOnlineStatus = 'EVERYONE',
    this.privacyProfilePhoto = 'EVERYONE',
    this.privacyAbout = 'EVERYONE',
    this.readReceipts = true,
    this.typingIndicators = true,
    this.notificationsMessages = true,
    this.notificationsCalls = true,
    this.notificationsGroups = true,
    this.notificationSound = 'Default',
    this.notificationVibrate = true,
    this.enterIsSend = false,
    this.mediaAutoDownloadWifi = true,
    this.mediaAutoDownloadCellular = false,
    this.themeMode = 'LIGHT',
    this.language = 'en',
  });

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) {
    return UserSettingsModel(
      id: json['id'] is int ? json['id'] : (json['id'] != null ? int.tryParse(json['id'].toString()) : null),
      userId: json['user_id'] is int ? json['user_id'] : (json['user_id'] != null ? int.tryParse(json['user_id'].toString()) : null),
      privacyLastSeen: json['privacy_last_seen']?.toString() ?? 'EVERYONE',
      privacyOnlineStatus: json['privacy_online_status']?.toString() ?? 'EVERYONE',
      privacyProfilePhoto: json['privacy_profile_photo']?.toString() ?? 'EVERYONE',
      privacyAbout: json['privacy_about']?.toString() ?? 'EVERYONE',
      readReceipts: json['read_receipts'] == true || json['read_receipts'] == 1,
      typingIndicators: json['typing_indicators'] == true || json['typing_indicators'] == 1,
      notificationsMessages: json['notifications_messages'] == null || json['notifications_messages'] == true || json['notifications_messages'] == 1,
      notificationsCalls: json['notifications_calls'] == null || json['notifications_calls'] == true || json['notifications_calls'] == 1,
      notificationsGroups: json['notifications_groups'] == null || json['notifications_groups'] == true || json['notifications_groups'] == 1,
      notificationSound: json['notification_sound']?.toString() ?? 'Default',
      notificationVibrate: json['notification_vibrate'] == null || json['notification_vibrate'] == true || json['notification_vibrate'] == 1,
      enterIsSend: json['enter_is_send'] == true || json['enter_is_send'] == 1,
      mediaAutoDownloadWifi: json['media_auto_download_wifi'] == null || json['media_auto_download_wifi'] == true || json['media_auto_download_wifi'] == 1,
      mediaAutoDownloadCellular: json['media_auto_download_cellular'] == true || json['media_auto_download_cellular'] == 1,
      themeMode: json['theme_mode']?.toString() ?? 'LIGHT',
      language: json['language']?.toString() ?? 'en',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'privacy_last_seen': privacyLastSeen,
      'privacy_online_status': privacyOnlineStatus,
      'privacy_profile_photo': privacyProfilePhoto,
      'privacy_about': privacyAbout,
      'read_receipts': readReceipts,
      'typing_indicators': typingIndicators,
      'notifications_messages': notificationsMessages,
      'notifications_calls': notificationsCalls,
      'notifications_groups': notificationsGroups,
      'notification_sound': notificationSound,
      'notification_vibrate': notificationVibrate,
      'enter_is_send': enterIsSend,
      'media_auto_download_wifi': mediaAutoDownloadWifi,
      'media_auto_download_cellular': mediaAutoDownloadCellular,
      'theme_mode': themeMode,
      'language': language,
    };
  }

  UserSettingsModel copyWith({
    int? id,
    int? userId,
    String? privacyLastSeen,
    String? privacyOnlineStatus,
    String? privacyProfilePhoto,
    String? privacyAbout,
    bool? readReceipts,
    bool? typingIndicators,
    bool? notificationsMessages,
    bool? notificationsCalls,
    bool? notificationsGroups,
    String? notificationSound,
    bool? notificationVibrate,
    bool? enterIsSend,
    bool? mediaAutoDownloadWifi,
    bool? mediaAutoDownloadCellular,
    String? themeMode,
    String? language,
  }) {
    return UserSettingsModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      privacyLastSeen: privacyLastSeen ?? this.privacyLastSeen,
      privacyOnlineStatus: privacyOnlineStatus ?? this.privacyOnlineStatus,
      privacyProfilePhoto: privacyProfilePhoto ?? this.privacyProfilePhoto,
      privacyAbout: privacyAbout ?? this.privacyAbout,
      readReceipts: readReceipts ?? this.readReceipts,
      typingIndicators: typingIndicators ?? this.typingIndicators,
      notificationsMessages: notificationsMessages ?? this.notificationsMessages,
      notificationsCalls: notificationsCalls ?? this.notificationsCalls,
      notificationsGroups: notificationsGroups ?? this.notificationsGroups,
      notificationSound: notificationSound ?? this.notificationSound,
      notificationVibrate: notificationVibrate ?? this.notificationVibrate,
      enterIsSend: enterIsSend ?? this.enterIsSend,
      mediaAutoDownloadWifi: mediaAutoDownloadWifi ?? this.mediaAutoDownloadWifi,
      mediaAutoDownloadCellular: mediaAutoDownloadCellular ?? this.mediaAutoDownloadCellular,
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
    );
  }
}
