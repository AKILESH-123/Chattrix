import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late Dio dio;
  Future<String?>? _refreshFuture;

  Future<String?> _refreshAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(AppConstants.keyRefreshToken);
    if (refreshToken == null || refreshToken.isEmpty) return null;

    try {
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: AppConstants.baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {'Content-Type': 'application/json'},
        ),
      );
      final res = await refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      if (res.statusCode == 200 && res.data != null && res.data['success'] == true) {
        final tokens = res.data['data']?['tokens'] ?? res.data['tokens'] ?? res.data['data'];
        final newAccess = tokens?['accessToken'] as String?;
        final newRefresh = tokens?['refreshToken'] as String?;
        if (newAccess != null && newAccess.isNotEmpty) {
          await prefs.setString(AppConstants.keyAccessToken, newAccess);
          if (newRefresh != null && newRefresh.isNotEmpty) {
            await prefs.setString(AppConstants.keyRefreshToken, newRefresh);
          }
          return newAccess;
        }
      }
      return null;
    } on DioException catch (e) {
      // Only clear stored tokens if the refresh token itself is rejected (401/403)
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) {
        await prefs.remove(AppConstants.keyAccessToken);
        await prefs.remove(AppConstants.keyRefreshToken);
        await prefs.remove(AppConstants.keyUserData);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  ApiService._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Auth Interceptor with automatic single-flight JWT refresh
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Dynamically ensure baseUrl matches current platform at request time
          options.baseUrl = AppConstants.baseUrl;
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString(AppConstants.keyAccessToken);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          final statusCode = error.response?.statusCode;
          final path = error.requestOptions.path;
          final isAuthEndpoint = path.contains('/auth/login') ||
              path.contains('/auth/register') ||
              path.contains('/auth/google') ||
              path.contains('/auth/refresh') ||
              path.contains('/auth/logout');
          final alreadyRetried = error.requestOptions.extra['retried'] == true;

          if (statusCode == 401 && !isAuthEndpoint && !alreadyRetried) {
            _refreshFuture ??= _refreshAccessToken().whenComplete(() {
              _refreshFuture = null;
            });
            final newToken = await _refreshFuture;
            if (newToken != null && newToken.isNotEmpty) {
              final opts = error.requestOptions;
              opts.extra['retried'] = true;
              opts.headers['Authorization'] = 'Bearer $newToken';
              try {
                final retryResponse = await dio.fetch(opts);
                return handler.resolve(retryResponse);
              } on DioException catch (retryError) {
                return handler.next(retryError);
              }
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  // Auth Endpoints
  Future<Response> register(Map<String, dynamic> data) async {
    return await dio.post('/auth/register', data: data);
  }

  Future<Response> login(Map<String, dynamic> data) async {
    return await dio.post('/auth/login', data: data);
  }

  Future<Response> googleLogin(Map<String, dynamic> data) async {
    return await dio.post('/auth/google', data: data);
  }

  Future<Response> forgotPassword(String email) async {
    return await dio.post('/auth/forgot-password', data: {'email': email});
  }

  Future<Response> resetPassword(String token, String newPassword) async {
    return await dio.post('/auth/reset-password', data: {'token': token, 'newPassword': newPassword});
  }

  Future<Response> logout() async {
    return await dio.post('/auth/logout');
  }

  Future<Response> logoutAll() async {
    return await dio.post('/auth/logout-all');
  }

  Future<Response> getSessions() async {
    return await dio.get('/auth/sessions');
  }

  Future<Response> revokeSession(dynamic sessionId) async {
    return await dio.delete('/auth/sessions/$sessionId');
  }

  // User Endpoints
  Future<Response> getMe() async {
    return await dio.get('/users/me');
  }

  Future<Response> updateMe(Map<String, dynamic> data) async {
    return await dio.put('/users/me', data: data);
  }

  Future<Response> changePassword(String currentPassword, String newPassword) async {
    return await dio.put('/users/me/password', data: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
  }

  Future<Response> changeEmail(String newEmail, {String? password}) async {
    return await dio.put('/users/me/email', data: {
      'newEmail': newEmail,
      'password': ?password,
    });
  }

  Future<Response> deleteAccount({String? password}) async {
    return await dio.delete('/users/me', data: {
      'password': ?password,
    });
  }

  Future<Response> getUserSettings() async {
    return await dio.get('/users/me/settings');
  }

  Future<Response> updateUserSettings(Map<String, dynamic> data) async {
    return await dio.put('/users/me/settings', data: data);
  }

  Future<Response> uploadAvatar(String filePath) async {
    FormData formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(filePath),
    });
    return await dio.post('/users/me/avatar', data: formData);
  }

  Future<Response> searchUsers(String query) async {
    return await dio.get('/users/search', queryParameters: {'q': query});
  }


  // Conversation Endpoints
  Future<Response> getConversations() async {
    return await dio.get('/conversations');
  }

  Future<Response> createConversation(Map<String, dynamic> data) async {
    return await dio.post('/conversations', data: data);
  }

  Future<Response> getConversationById(int id) async {
    return await dio.get('/conversations/$id');
  }

  Future<Response> markConversationAsRead(int conversationId) async {
    return await dio.post('/conversations/$conversationId/read');
  }

  Future<Response> muteConversation(int conversationId, {required bool mute, String? duration}) async {
    return await dio.post('/conversations/$conversationId/mute', data: {
      'mute': mute,
      'duration': ?duration,
    });
  }

  Future<Response> setDisappearingMessages(int conversationId, String duration) async {
    return await dio.post('/conversations/$conversationId/disappearing', data: {
      'duration': duration,
    });
  }

  Future<Response> setChatTheme(int conversationId, String theme) async {
    return await dio.post('/conversations/$conversationId/theme', data: {
      'theme': theme,
    });
  }

  Future<Response> clearChat(int conversationId) async {
    return await dio.post('/conversations/$conversationId/clear');
  }

  // Message Endpoints
  Future<Response> getMessages(int conversationId, {int? beforeId, int limit = 50}) async {
    return await dio.get(
      '/messages/$conversationId',
      queryParameters: {
        'beforeId': ?beforeId,
        'limit': limit,
      },
    );
  }

  Future<Response> sendMessage(Map<String, dynamic> data) async {
    return await dio.post('/messages', data: data);
  }

  Future<Response> editMessage(int messageId, String text) async {
    return await dio.put('/messages/$messageId', data: {'text': text});
  }

  Future<Response> deleteMessage(int messageId, {String deleteType = 'for_everyone'}) async {
    return await dio.delete('/messages/$messageId', data: {'deleteType': deleteType});
  }

  Future<Response> deleteConversation(int conversationId) async {
    return await dio.delete('/conversations/$conversationId');
  }

  Future<Response> reactToMessage(int messageId, String? reaction) async {
    return await dio.post('/messages/$messageId/reactions', data: {'reaction': reaction});
  }

  // Media Endpoints
  Future<Response> uploadMedia(String filePath, {int? duration}) async {
    FormData formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'duration': ?duration,
    });
    return await dio.post('/media/upload', data: formData);
  }

  Future<Response> registerMedia(Map<String, dynamic> data) async {
    return await dio.post('/media/register', data: data);
  }

  // Call Endpoints
  Future<Response> getIceServers() async {
    return await dio.get('/calls/ice-servers');
  }

  Future<Response> getCallHistory() async {
    return await dio.get('/calls');
  }

  Future<Response> initiateCall(int receiverId, String callType) async {
    return await dio.post('/calls', data: {'receiverId': receiverId, 'callType': callType});
  }

  Future<Response> updateCallStatus(dynamic callId, String status, {int? duration, String? endReason}) async {
    final payload = <String, dynamic>{'status': status};
    if (duration != null) payload['duration'] = duration;
    if (endReason != null) payload['endReason'] = endReason;
    return await dio.put('/calls/$callId', data: payload);
  }

  Future<Response> deleteCall(dynamic callId) async {
    return await dio.delete('/calls/$callId');
  }

  Future<Response> clearCallHistory() async {
    return await dio.delete('/calls');
  }

  // Contacts Endpoints
  Future<Response> getContacts() async {
    return await dio.get('/contacts');
  }

  Future<Response> addContact(int contactUserId, {String? customName}) async {
    return await dio.post('/contacts', data: {'contactUserId': contactUserId, 'customName': customName});
  }

  Future<Response> addContactByEmail(String email) async {
    return await dio.post('/contacts/add-by-email', data: {'email': email});
  }

  Future<Response> getContactRequests() async {
    return await dio.get('/contacts/requests');
  }

  Future<Response> acceptContactRequest(int requestId) async {
    return await dio.post('/contacts/requests/$requestId/accept');
  }

  Future<Response> rejectContactRequest(int requestId) async {
    return await dio.post('/contacts/requests/$requestId/reject');
  }

  Future<Response> cancelContactRequest(int requestId) async {
    return await dio.delete('/contacts/requests/$requestId');
  }

  Future<Response> deleteContact(int contactUserId) async {
    return await dio.delete('/contacts/$contactUserId');
  }

  Future<Response> getBlockedUsers() async {
    return await dio.get('/users/blocked');
  }

  Future<Response> blockUser(int userId) async {
    return await dio.post('/users/$userId/block');
  }

  Future<Response> unblockUser(int userId) async {
    return await dio.delete('/users/$userId/block');
  }

  Future<Response> reportUser(Map<String, dynamic> data) async {
    return await dio.post('/reports', data: data);
  }

  // Notifications Endpoints
  Future<Response> getNotifications() async {
    return await dio.get('/notifications');
  }

  Future<Response> markNotificationAsRead(int id) async {
    return await dio.put('/notifications/$id/read');
  }

  Future<Response> markAllNotificationsAsRead() async {
    return await dio.put('/notifications/read-all');
  }
}
