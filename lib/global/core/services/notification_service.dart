import 'package:edtech/global/core/constants/text/text_color.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  late final FlutterLocalNotificationsPlugin _plugin;

  NotificationService._();

  Future<void> init() async {
    _plugin = FlutterLocalNotificationsPlugin();

    const androidSettings = AndroidInitializationSettings('notification_icon');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _createTestChannel();
    await _requestPermission();
  }

  Future<void> _requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();
    }
  }

  Future<void> _createTestChannel() async {
    await _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
      const AndroidNotificationChannel(
        'test_notifications',
        'Test Notifications',
        description: 'Channel for testing push notification UI',
        importance: Importance.high,
      ),
    );
  }

  void _onNotificationTap(NotificationResponse response) {}

  Future<void> showTestNotification({
    int id = 1,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await _requestPermission();
      final androidDetails = AndroidNotificationDetails(
        'test_notifications',
        'Test Notifications',
        channelDescription: 'Channel for testing push notification UI',
        importance: Importance.high,
        priority: Priority.high,
        icon: 'notification_icon',
        color: TextColor.appColor,
        showWhen: true,
        autoCancel: true,
        styleInformation: BigTextStyleInformation(body),
      );
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      await _plugin.show(id, title, body, details, payload: payload);
    } catch (_) {}
  }
}
