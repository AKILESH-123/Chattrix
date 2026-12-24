import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class DeviceInfoHelper {
  static final DeviceInfoPlugin _plugin = DeviceInfoPlugin();

  /// Returns a readable device name such as "Redmi Note 13 – Android"
  /// or "iPhone – iOS" or "Web Browser – Chrome".
  static Future<String> getReadableDeviceName() async {
    try {
      if (kIsWeb) {
        final web = await _plugin.webBrowserInfo;
        return '${web.browserName.name} – Web';
      }
      if (Platform.isAndroid) {
        final android = await _plugin.androidInfo;
        final manufacturer = android.manufacturer.trim();
        final model = android.model.trim();
        final label = model.toLowerCase().startsWith(manufacturer.toLowerCase())
            ? model
            : '$manufacturer $model'.trim();
        return '${label.isNotEmpty ? label : 'Android Device'} – Android';
      }
      if (Platform.isIOS) {
        final ios = await _plugin.iosInfo;
        final name = ios.utsname.machine.isNotEmpty ? ios.model : 'iPhone';
        return '$name – iOS';
      }
    } catch (_) {
      // Fallback below
    }
    return 'Mobile Device';
  }
}
