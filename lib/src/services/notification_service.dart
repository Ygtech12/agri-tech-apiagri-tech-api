import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = 
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // 1. የኖትፊኬሽን ፈቃድ መጠየቂያ (ለ Android 13+)
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // ተጠቃሚው ኖትፊኬሽኑን ሲነካው የሚፈጠር ተግባር እዚህ መጻፍ ይቻላል
      },
    );
  }

  // ሀ. ለጠቅላላ መረጃ (በ main.dart ላይ ለነበረው ስህተት መፍትሄ)
  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'general_channel',
      'ጠቅላላ መረጃዎች',
      channelDescription: 'ለአፑ አጠቃላይ መረጃዎች የሚያገለግል',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    const NotificationDetails notificationDetails = 
        NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      1, // የተለየ ID
      title,
      body,
      notificationDetails,
    );
  }

  // ለ. ለአየር ፀባይ ኖትፊኬሽን (ቀድሞ የነበረው)
  static Future<void> showWeatherNotification({
    required String city, 
    required String temp, 
    required String desc
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'weather_channel',
      'የአየር ፀባይ ማሳሰቢያ',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails notificationDetails = 
        NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      0,
      'የአየር ፀባይ መረጃ - $city 📍',
      'የአሁኑ ሙቀት $temp ሲሆን ሁኔታው $desc ነው። ለሰብልዎ ጥንቃቄ ያድርጉ!',
      notificationDetails,
    );
  }
}