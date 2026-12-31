import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:chattrix/core/services/api_service.dart';
import 'package:chattrix/core/widgets/update_dialog.dart';

/// Checks the backend for a newer Chattrix APK release and shows the
/// in-app [UpdateDialog] automatically once per app session.
class AppUpdateChecker {
  static bool _checkedThisSession = false;

  static Future<void> check(BuildContext context, {bool force = false}) async {
    if (!force && _checkedThisSession) return;
    _checkedThisSession = true;

    try {
      final pkg = await PackageInfo.fromPlatform();
      final currentVersion = pkg.version;
      final currentBuild = int.tryParse(pkg.buildNumber) ?? 1;

      final res = await ApiService().dio.get('/app/version');
      final data = res.data;
      if (data is Map<String, dynamic> && data['success'] == true) {
        final info = AppUpdateInfo.fromJson(data);
        final hasUpdate = AppUpdateInfo.isNewerVersion(
          currentVersion,
          currentBuild,
          info.latestVersion,
          info.latestBuildNumber,
        );
        if (hasUpdate && info.downloadUrl.isNotEmpty && context.mounted) {
          await UpdateDialog.show(
            context,
            currentVersion: currentVersion,
            info: info,
          );
        }
      }
    } catch (_) {
      // Offline or unreachable — fail silently without interrupting the user
    }
  }
}
