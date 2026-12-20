import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/user_model.dart';
import '../../core/services/api_service.dart';
import '../../core/services/socket_service.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _api = ApiService();
  final SocketService _socket = SocketService();

  AuthNotifier() : super(AuthState(isLoading: true)) {
    checkAuth();
  }

  String _extractErrorMessage(dynamic e) {
    if (e is DioException) {
      if (e.response != null && e.response?.data != null) {
        if (e.response!.data is Map && e.response!.data['message'] != null) {
          return e.response!.data['message'].toString();
        }
      }
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        return 'Unable to reach backend server. Please check your connection or ensure backend is running.';
      }
      if (e.type == DioExceptionType.connectionError) {
        return 'Server connection failed. Make sure backend is running on port 5000.';
      }
      return e.message ?? 'Network error occurred.';
    }
    return e.toString();
  }

  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true, error: null);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyAccessToken);
    final userDataStr = prefs.getString(AppConstants.keyUserData);

    if (token != null) {
      if (userDataStr != null) {
        try {
          final userData = jsonDecode(userDataStr);
          final user = UserModel.fromJson(userData);
          state = AuthState(user: user, isAuthenticated: true, isLoading: false);
          _socket.connect();
        } catch (_) {}
      }
      try {
        final res = await _api.getMe();
        if (res.data != null && res.data['success'] == true) {
          final freshUser = UserModel.fromJson(res.data['data']['user']);
          await prefs.setString(AppConstants.keyUserData, jsonEncode(freshUser.toJson()));
          state = AuthState(user: freshUser, isAuthenticated: true, isLoading: false);
          _socket.connect();
          return;
        }
      } catch (e) {
        // If offline or network error, rely on cached userData
        if (state.isAuthenticated) return;
      }
    }
    state = AuthState(isAuthenticated: false, isLoading: false);
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _api.login({
        'email': email,
        'password': password,
        'deviceName': 'Flutter Client',
        'deviceType': 'Mobile/Web',
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final user = UserModel.fromJson(data['user']);
        final token = data['tokens']['accessToken'];
        final refreshToken = data['tokens']['refreshToken'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyAccessToken, token);
        await prefs.setString(AppConstants.keyRefreshToken, refreshToken);
        await prefs.setString(AppConstants.keyUserData, jsonEncode(user.toJson()));

        state = AuthState(user: user, isAuthenticated: true, isLoading: false);
        _socket.connect();
        return true;
      } else {
        state = state.copyWith(isLoading: false, error: response.data['message']);
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _extractErrorMessage(e));
      return false;
    }
  }

  Future<bool> loginWithGoogle({
    required String email,
    required String fullName,
    String? photoUrl,
    String? idToken,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _api.googleLogin({
        'email': email,
        'fullName': fullName,
        'photoUrl': photoUrl,
        'idToken': idToken,
        'deviceName': 'Flutter Client',
        'deviceType': 'Mobile/Web',
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final user = UserModel.fromJson(data['user']);
        final token = data['tokens']['accessToken'];
        final refreshToken = data['tokens']['refreshToken'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyAccessToken, token);
        await prefs.setString(AppConstants.keyRefreshToken, refreshToken);
        await prefs.setString(AppConstants.keyUserData, jsonEncode(user.toJson()));

        state = AuthState(user: user, isAuthenticated: true, isLoading: false);
        _socket.connect();
        return true;
      } else {
        state = state.copyWith(isLoading: false, error: response.data['message']);
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _extractErrorMessage(e));
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
    String? phoneNumber,
    String? about,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _api.register({
        'fullName': fullName,
        'username': username,
        'email': email,
        'password': password,
        'phoneNumber': phoneNumber,
        'about': about,
        'deviceName': 'Flutter Client',
        'deviceType': 'Mobile/Web',
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final user = UserModel.fromJson(data['user']);
        final token = data['tokens']['accessToken'];
        final refreshToken = data['tokens']['refreshToken'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyAccessToken, token);
        await prefs.setString(AppConstants.keyRefreshToken, refreshToken);
        await prefs.setString(AppConstants.keyUserData, jsonEncode(user.toJson()));

        state = AuthState(user: user, isAuthenticated: true, isLoading: false);
        _socket.connect();
        return true;
      } else {
        state = state.copyWith(isLoading: false, error: response.data['message']);
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _extractErrorMessage(e));
      return false;
    }
  }

  Future<void> updateUser(UserModel updatedUser) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUserData, jsonEncode(updatedUser.toJson()));
    state = state.copyWith(user: updatedUser);
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {}
    _socket.disconnect();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyAccessToken);
    await prefs.remove(AppConstants.keyRefreshToken);
    await prefs.remove(AppConstants.keyUserData);
    state = AuthState(isAuthenticated: false, isLoading: false);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
