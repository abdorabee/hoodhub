import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'firebase_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Request notification permissions
    await Permission.notification.request();

    // Initialize local notifications
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification taps when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Handle notification tap when app is terminated
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification != null) {
      await _showLocalNotification(
        title: notification.title ?? 'HoodHub',
        body: notification.body ?? '',
        payload: message.data.toString(),
      );
    }
  }

  static void _handleNotificationTap(RemoteMessage message) {
    // Handle navigation based on notification data
    final data = message.data;
    print('Notification tapped with data: $data');
    
    // TODO: Implement navigation logic based on notification type
    // Example: Navigate to order tracking screen if it's an order update
  }

  static void _onNotificationTapped(NotificationResponse response) {
    print('Local notification tapped: ${response.payload}');
    // TODO: Handle local notification tap
  }

  static Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'hoodhub_channel',
      'HoodHub Notifications',
      channelDescription: 'Notifications for order updates and promotions',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  static Future<void> subscribeToOrderUpdates(String userId) async {
    await FirebaseService.messaging.subscribeToTopic('user_$userId');
  }

  static Future<void> unsubscribeFromOrderUpdates(String userId) async {
    await FirebaseService.messaging.unsubscribeFromTopic('user_$userId');
  }

  static Future<void> subscribeToCourierNotifications(String courierId) async {
    await FirebaseService.messaging.subscribeToTopic('courier_$courierId');
    await FirebaseService.messaging.subscribeToTopic('new_orders');
  }

  static Future<void> unsubscribeFromCourierNotifications(String courierId) async {
    await FirebaseService.messaging.unsubscribeFromTopic('courier_$courierId');
    await FirebaseService.messaging.unsubscribeFromTopic('new_orders');
  }

  static Future<void> sendOrderStatusNotification({
    required String userId,
    required String orderId,
    required String status,
    required String storeName,
  }) async {
    // This would typically be called from a cloud function
    // For demo purposes, we'll show a local notification
    await _showLocalNotification(
      title: 'Order Update',
      body: 'Your order from $storeName is now $status',
      payload: 'order_$orderId',
    );
  }

  static Future<void> sendNewOrderNotification({
    required String courierId,
    required String orderId,
    required double earnings,
  }) async {
    // This would typically be called from a cloud function
    await _showLocalNotification(
      title: 'New Order Available',
      body: 'New delivery opportunity - Earn \$${earnings.toStringAsFixed(2)}',
      payload: 'new_order_$orderId',
    );
  }
}
