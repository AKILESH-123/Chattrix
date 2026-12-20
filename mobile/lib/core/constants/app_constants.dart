
class AppConstants {
  static const String appName = 'Chattrix';

  // Physical Android devices use adb reverse to reach 127.0.0.1 on the host.
  // Android emulators and Wi-Fi devices can use the server settings dialog
  // to switch to 10.0.2.2 or the host machine's LAN IP.
  static String serverHost = '127.0.0.1';

  static String get baseUrl {
    return 'http://$serverHost:5000/api/v1';
  }

  static String get socketUrl {
    return 'http://$serverHost:5000';
  }

  static String get baseMediaUrl {
    return 'http://$serverHost:5000';
  }

  // Firebase Web Client ID used as serverClientId for Android Google Sign-In
  static const String googleServerClientId =
      '566434621715-01vqjp6k42lu26nq5ds7to2v46rnp1m4.apps.googleusercontent.com';


  // Storage Keys
  static const String keyAccessToken = 'chattrix_access_token';
  static const String keyRefreshToken = 'chattrix_refresh_token';
  static const String keyUserData = 'chattrix_user_data';
  static const String keyThemeMode = 'chattrix_theme_mode';
}
