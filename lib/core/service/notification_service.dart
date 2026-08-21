import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

// Top-level handler for background messages — must be outside any class
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await NotificationService.showLocalNotification(message);
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _messaging       = FirebaseMessaging.instance;
  final _localNotif      = FlutterLocalNotificationsPlugin();

  // Channel for orders — matches your backend NotificationType
  static const _ordersChannel = AndroidNotificationChannel(
    'orders',
    'Order Updates',
    description: 'Notifications about your order status',
    importance:  Importance.high,
    playSound:   true,
  );

  static const _paymentsChannel = AndroidNotificationChannel(
    'payments',
    'Payment Updates',
    description: 'Payment confirmations and alerts',
    importance:  Importance.max,
    playSound:   true,
  );

  // Called once in main() before runApp
  Future<void> initialise() async {
    // ── 1. Register background handler ──────────────────────────────────
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // ── 2. Request permission ────────────────────────────────────────────
    await _messaging.requestPermission(
      alert:         true,
      badge:         true,
      sound:         true,
      announcement:  false,
      carPlay:       false,
      criticalAlert: false,
      provisional:   false,
    );

    // ── 3. Create Android notification channels ──────────────────────────
    await _localNotif
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_ordersChannel);

    await _localNotif
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_paymentsChannel);

    // ── 4. Initialise local notifications plugin ─────────────────────────
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS:     DarwinInitializationSettings(
        requestAlertPermission: false,  // already requested above
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _localNotif.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onLocalNotifTapped,
    );

    // ── 5. iOS foreground presentation options ────────────────────────────
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // ── 6. Foreground message handler ─────────────────────────────────────
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // ── 7. Handle notification tap when app was in background ─────────────
    FirebaseMessaging.onMessageOpenedApp.listen(_onNotificationTapped);

    // ── 8. Handle notification tap that launched the app from terminated ──
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleDeepLink(initialMessage.data);
    }
  }

  // ── Token management ───────────────────────────────────────────────────────

  Future<String?> getToken() => _messaging.getToken();

  void onTokenRefresh(void Function(String token) handler) =>
      _messaging.onTokenRefresh.listen(handler);

  // ── Message handlers ───────────────────────────────────────────────────────

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    // Android does not show a heads-up notification when app is foreground
    // Show it manually via flutter_local_notifications
    await showLocalNotification(message);
  }

  void _onNotificationTapped(RemoteMessage message) =>
      _handleDeepLink(message.data);

  void _onLocalNotifTapped(NotificationResponse response) {
    if (response.payload == null) return;
    final data = jsonDecode(response.payload!) as Map<String, dynamic>;
    _handleDeepLink(data);
  }

  // ── Deep link routing ──────────────────────────────────────────────────────
  // Your backend sends { "screen": "OrderDetail", "orderId": "..." }
  // in the notification payload — route here

  static void Function(Map<String, dynamic>)? onDeepLink;

  void _handleDeepLink(Map<String, dynamic> data) {
    if (onDeepLink != null) {
      onDeepLink!(data);
    }
  }

  // ── Show local notification ────────────────────────────────────────────────

  static Future<void> showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final plugin = FlutterLocalNotificationsPlugin();

    // Pick the right channel based on notification type
    final type    = message.data['type'] as String? ?? '';
    final channel = type.contains('Payment')
        ? 'payments'
        : 'orders';

    await plugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel,
          channel == 'payments' ? 'Payment Updates' : 'Order Updates',
          channelDescription: channel == 'payments'
              ? 'Payment confirmations and alerts'
              : 'Notifications about your order status',
          importance:  Importance.high,
          priority:    Priority.high,
          icon:        '@mipmap/ic_launcher',
          color:       const Color(0xFFE94560),
          playSound:   true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }
}