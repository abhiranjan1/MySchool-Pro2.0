import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide notification channel ids. Kept in one place so every call site
/// (local notifications and FCM) agrees on the same channel.
abstract final class NotificationChannels {
  static const general = AndroidNotificationChannel(
    'educonnect_general',
    'General',
    description: 'Notices, homework, exam and fee updates.',
    importance: Importance.high,
  );
}

/// Shows in-app notifications in both demo mode (purely local, no backend
/// needed) and production mode (Firebase Cloud Messaging), through one
/// shared surface so the rest of the app never has to care which one is
/// active.
///
/// Local notifications work everywhere, with no setup beyond the OS
/// permission prompt. FCM push-from-server only activates once a real
/// Firebase project is configured (`initFirebaseMessaging` is a no-op
/// otherwise) — see docs/DEPLOYMENT.md for that one-time setup.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _enabledPrefsKey = 'push_notifications_enabled';

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _fcmActive = false;

  bool get isFcmActive => _fcmActive;

  /// Whether the person has push notifications turned on in Settings.
  /// Defaults to on, matching the toggle's previous hardcoded `value: true`.
  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledPrefsKey) ?? true;
  }

  /// Persists the Settings toggle. When turning notifications on, this also
  /// runs [init] (which triggers the OS permission prompt on first call) so
  /// flipping the switch has an immediate, real effect rather than only
  /// changing a stored flag.
  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledPrefsKey, enabled);
    if (enabled) await init();
  }

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    try {
      await _local.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit),
      );
      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(NotificationChannels.general);
    } catch (e) {
      debugPrint('NotificationService: local init failed — $e');
    }
  }

  /// Shows an immediate local notification. Works in demo mode and in
  /// production — this never depends on Firebase being configured.
  Future<void> showLocal({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!await isEnabled()) return;
    if (!_initialized) await init();
    try {
      await _local.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            NotificationChannels.general.id,
            NotificationChannels.general.name,
            channelDescription: NotificationChannels.general.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: payload,
      );
    } catch (e) {
      debugPrint('NotificationService: showLocal failed — $e');
    }
  }

  /// Wires Firebase Cloud Messaging for real push-from-server delivery.
  /// Safe to call unconditionally: it's a no-op whenever Firebase hasn't
  /// actually initialized (demo mode, or no `firebase_options.dart` yet).
  Future<void> initFirebaseMessaging() async {
    if (Firebase.apps.isEmpty) {
      debugPrint(
        'NotificationService: Firebase not configured — FCM stays off, '
        'local notifications still work.',
      );
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      // Foreground FCM messages don't show a system notification by
      // themselves on Android — surface them through the same local
      // notification channel used everywhere else.
      FirebaseMessaging.onMessage.listen((message) {
        final notification = message.notification;
        if (notification == null) return;
        showLocal(
          title: notification.title ?? 'EduConnect',
          body: notification.body ?? '',
          payload: message.data['route'] as String?,
        );
      });

      _fcmActive = true;
    } catch (e) {
      debugPrint('NotificationService: FCM init failed — $e');
    }
  }

  String? _tokenListenerUserId;

  /// Saves this device's FCM token onto `users/{uid}.fcmTokens` (an array,
  /// since one person may be signed in on several devices) so the
  /// `functions/` Cloud Functions (onNoticeCreated, onHomeworkCreated,
  /// onExamResultCreated) know where to push to. Call this once right
  /// after a successful login/session-restore.
  ///
  /// Safe to call unconditionally: a no-op in demo mode or before Firebase
  /// has initialized, exactly like [initFirebaseMessaging]. Also sets up a
  /// listener so a token rotation (which does happen — tokens aren't
  /// permanent) keeps the stored value current instead of silently going
  /// stale.
  Future<void> syncTokenForUser(String userId) async {
    if (Firebase.apps.isEmpty) return;

    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _saveToken(userId, token);
      }
    } catch (e) {
      debugPrint('NotificationService: could not read FCM token — $e');
    }

    if (_tokenListenerUserId == userId) return;
    _tokenListenerUserId = userId;
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      if (_tokenListenerUserId == userId) _saveToken(userId, newToken);
    });
  }

  Future<void> _saveToken(String userId, String token) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).set({
        'fcmTokens': FieldValue.arrayUnion([token]),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('NotificationService: could not save FCM token — $e');
    }
  }

  /// Removes this device's current token from the signed-out user's doc,
  /// so a shared/handed-down device doesn't keep receiving their pushes
  /// after they log out. Best-effort — failures are swallowed since a
  /// stale token is pruned automatically anyway once FCM reports it dead.
  Future<void> clearTokenForUser(String userId) async {
    if (Firebase.apps.isEmpty) return;
    _tokenListenerUserId = null;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      await FirebaseFirestore.instance.collection('users').doc(userId).set({
        'fcmTokens': FieldValue.arrayRemove([token]),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('NotificationService: could not clear FCM token — $e');
    }
  }
}
