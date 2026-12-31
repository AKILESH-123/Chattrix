import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chattrix/core/models/navbar_item_model.dart';
import 'package:chattrix/core/services/api_service.dart';

class NavbarConfigNotifier extends StateNotifier<List<NavbarItemModel>> {
  static const _cacheKey = 'chattrix_navbar_config_v1';

  NavbarConfigNotifier() : super(NavbarItemModel.defaultItems) {
    _loadCached();
  }

  Future<void> _loadCached() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final parsed = decoded
              .whereType<Map<String, dynamic>>()
              .map(NavbarItemModel.fromJson)
              .where((i) => i.isEnabled)
              .toList();
          if (parsed.isNotEmpty) {
            state = parsed;
          }
        }
      }
    } catch (_) {
      // Keep safe defaults
    }
  }

  Future<void> _saveCache(List<NavbarItemModel> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _cacheKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> refresh() async {
    try {
      final res = await ApiService().dio.get(
        '/navbar/config',
        queryParameters: {'_t': DateTime.now().millisecondsSinceEpoch},
      );
      final data = res.data;
      if (data is Map && data['success'] == true && data['data'] is Map) {
        final rawItems = data['data']['items'];
        if (rawItems is List) {
          final parsed = rawItems
              .whereType<Map>()
              .map((e) => NavbarItemModel.fromJson(Map<String, dynamic>.from(e)))
              .where((i) => i.isEnabled)
              .toList();
          if (parsed.isNotEmpty) {
            state = parsed;
            await _saveCache(parsed);
          }
        }
      }
    } catch (_) {
      // Offline or API unavailable: preserve cached/default items
    }
  }

  Future<void> applyFromSocket(dynamic payload) async {
    try {
      final rawItems = payload is Map ? payload['items'] : null;
      if (rawItems is List) {
        final parsed = rawItems
            .whereType<Map<String, dynamic>>()
            .map(NavbarItemModel.fromJson)
            .where((i) => i.isEnabled)
            .toList();
        if (parsed.isNotEmpty) {
          state = parsed;
          await _saveCache(parsed);
        }
      }
    } catch (_) {}
  }
}

final navbarConfigProvider =
    StateNotifierProvider<NavbarConfigNotifier, List<NavbarItemModel>>(
  (ref) => NavbarConfigNotifier(),
);
