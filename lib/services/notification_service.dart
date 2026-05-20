import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/player_data.dart';
import 'storage_service.dart';

/// Yerel bildirim servisi — günlük ödül & enerji dolması hatırlatıcısı.
class NotificationService {
  NotificationService({required this.storage, required this.playerData});

  final StorageService storage;
  final PlayerData playerData;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: ios),
      );
      _initialized = true;
    } catch (e) {
      debugPrint('[Notif] init error: $e');
    }
  }

  Future<void> requestPermission() async {
    try {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      await ios?.requestPermissions(alert: true, badge: true, sound: true);
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
    } catch (_) {}
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    try { await _plugin.cancelAll(); } catch (_) {}
  }

  /// Günlük ödül için her gün öğleden sonra bildirim plana ekler.
  Future<void> scheduleDailyReward() async {
    if (!_initialized || !playerData.notifEnabled) return;
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reward', 'Günlük Ödül',
          importance: Importance.high, priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.show(
        1001,
        'Günlük ödülün hazır! 🎁',
        'Seri bozulmasın — coin\'lerini almayı unutma.',
        details,
      );
    } catch (e) {
      debugPrint('[Notif] schedule error: $e');
    }
  }

  /// Enerji dolduğunda hatırlat.
  Future<void> scheduleEnergyFull() async {
    if (!_initialized || !playerData.notifEnabled) return;
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'energy_full', 'Enerji Dolu',
          importance: Importance.defaultImportance,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.show(
        1002,
        'Enerjin dolu! ⚡',
        'Macera bekliyor, yeni bölüm aç!',
        details,
      );
    } catch (_) {}
  }

  /// Etkinlik bildirimi
  Future<void> scheduleEvent(String title, String body) async {
    if (!_initialized || !playerData.notifEnabled) return;
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'events', 'Etkinlikler',
          importance: Importance.high, priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _plugin.show(1003, title, body, details);
    } catch (_) {}
  }
}
