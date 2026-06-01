import 'package:flutter/services.dart';

class NotificationShadeService {
  static const _channel = MethodChannel('notification_shade');

  static Future<bool> open() async {
    try {
      await _channel.invokeMethod('openNotificationShade');
      return true;
    } catch (_) {
      return false;
    }
  }
}
