import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_settings_model.dart';
import '../services/api_service.dart';
import '../theme/theme_provider.dart';

final settingsProvider = StateNotifierProvider<SettingsNotifier, AsyncValue<UserSettingsModel>>((ref) {
  return SettingsNotifier(ref);
});

class SettingsNotifier extends StateNotifier<AsyncValue<UserSettingsModel>> {
  final Ref ref;
  final ApiService _api = ApiService();

  SettingsNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetchSettings();
  }

  Future<void> fetchSettings() async {
    try {
      final res = await _api.getUserSettings();
      if (res.data != null && res.data['success'] == true) {
        final data = res.data['data']['settings'];
        final model = UserSettingsModel.fromJson(data ?? {});
        state = AsyncValue.data(model);
        _syncThemeWithModel(model.themeMode);
      } else {
        state = AsyncValue.data(UserSettingsModel());
      }
    } catch (_) {
      state = AsyncValue.data(UserSettingsModel()); // graceful fallback
    }

  }

  void _syncThemeWithModel(String themeStr) {
    if (themeStr == 'DARK') {
      ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
    } else if (themeStr == 'SYSTEM') {
      ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system);
    } else {
      ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
    }
  }

  Future<bool> updateSettings(UserSettingsModel newModel) async {
    final prev = state.value ?? UserSettingsModel();
    state = AsyncValue.data(newModel); // Optimistic UI update
    try {
      final res = await _api.updateUserSettings(newModel.toJson());
      if (res.data != null && res.data['success'] == true) {
        final data = res.data['data']['settings'];
        final updated = UserSettingsModel.fromJson(data ?? {});
        state = AsyncValue.data(updated);
        _syncThemeWithModel(updated.themeMode);
        return true;
      } else {
        state = AsyncValue.data(prev);
        return false;
      }
    } catch (_) {
      state = AsyncValue.data(prev);
      return false;
    }
  }

  Future<bool> updateSingle(String key, dynamic value) async {
    final current = state.value ?? UserSettingsModel();
    Map<String, dynamic> json = current.toJson();
    json[key] = value;
    final newModel = UserSettingsModel.fromJson(json);
    return await updateSettings(newModel);
  }
}
