
class AppConstants {
  static const String appName = 'Chattrix';

  // Production backend hosted on Render
  static String serverHost = 'chattrix-psq6.onrender.com';

  static String get baseUrl {
    return 'https://$serverHost/api/v1';
  }

  static String get socketUrl {
    return 'https://$serverHost';
  }

  static String get baseMediaUrl {
    return 'https://$serverHost';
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
