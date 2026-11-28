
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static const String webVapidKey =
      'BF1wFmHy_gLIQKYErwUYlDwR0MM5W7GznVLxalrqjCAry9SPzqygnWvyGJhKz8Vk2pHv6AIG5yCA7aGAXCSRbfc';

  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel =
      AndroidNotificationChannel(
    'smart_canteen_channel',
    'Smart Canteen Notifications',
    description: 'Notifikasi pesanan Smart Canteen',
    importance: Importance.high,
  );

  // 1. Inisialisasi notifikasi
  static Future<void> initialize() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      const initializationSettings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );

      await _localNotifications.initialize(initializationSettings);

      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      await androidPlugin?.createNotificationChannel(_channel);
    }

    // Pesan saat aplikasi sedang terbuka
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint(
        'Pesan diterima: ${message.notification?.title}',
      );

      if (!kIsWeb &&
          defaultTargetPlatform == TargetPlatform.android) {
        await _showAndroidNotification(message);
      }
    });

    // Pengguna membuka notifikasi
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('Notifikasi dibuka: ${message.data}');
    });

    // Token diperbarui otomatis
    _messaging.onTokenRefresh.listen((newToken) async {
      debugPrint('FCM Token berhasil diperbarui.');
      await _saveToken(newToken);
    });
  }

  // 2. Meminta izin notifikasi
  static Future<void> requestPermissionAndGetToken() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('Status izin: ${settings.authorizationStatus}');

    if (settings.authorizationStatus !=
            AuthorizationStatus.authorized &&
        settings.authorizationStatus !=
            AuthorizationStatus.provisional) {
      debugPrint('Izin notifikasi belum diberikan.');
      return;
    }

    final token = await _messaging.getToken(
      vapidKey: kIsWeb ? webVapidKey : null,
    );

    if (token == null || token.isEmpty) {
      debugPrint('FCM Token belum tersedia.');
      return;
    }

    await _saveToken(token);
  }

  // 3. Menyimpan token ke Firestore
  static Future<void> saveTokenForCurrentUser() async {
    try {
      final token = await _messaging.getToken(
        vapidKey: kIsWeb ? webVapidKey : null,
      );

      if (token == null || token.isEmpty) {
        debugPrint('FCM Token belum tersedia.');
        return;
      }

      await _saveToken(token);
    } catch (e) {
      debugPrint('Gagal mengambil FCM Token: $e');
    }
  }

  // 4. Proses penyimpanan token
  static Future<void> _saveToken(String token) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        debugPrint('Belum ada pengguna yang login.');
        return;
      }

      final platform = kIsWeb
          ? 'web'
          : defaultTargetPlatform == TargetPlatform.android
              ? 'android'
              : null;

      if (platform == null) {
        debugPrint('Platform belum didukung.');
        return;
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('fcmTokens')
          .doc(platform)
          .set({
        'token': token,
        'platform': platform,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('FCM Token berhasil disimpan untuk $platform.');
    } catch (e) {
      debugPrint('Gagal menyimpan FCM Token: $e');
    }
  }

  // 5. Menampilkan notifikasi lokal Android
  static Future<void> _showAndroidNotification(
    RemoteMessage message,
  ) async {
    final notification = message.notification;

    if (notification == null) return;

    await _localNotifications.show(
      notification.hashCode,
      notification.title ?? 'Smart Canteen',
      notification.body ?? 'Ada pemberitahuan baru.',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }
}
