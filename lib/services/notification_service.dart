import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Schedules the "rest is over" banner. A scheduled local notification fires
/// even when the app is in the background or the phone is locked.
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  static const _restId = 1001;
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(settings: settings);
    _ready = true;
  }

  Future<void> requestPermission() => _guard(() async {
    await init();
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true);
  });

  /// Notifications must never break a workout (e.g. permission denied, or no
  /// platform plugin in tests).
  Future<void> _guard(Future<void> Function() body) async {
    try {
      await body();
    } catch (_) {}
  }

  Future<void> scheduleRestOver({required Duration after, required String nextUp}) =>
      _guard(() => _scheduleRestOver(after, nextUp));

  Future<void> _scheduleRestOver(Duration after, String nextUp) async {
    await init();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'rest_timer',
        'Rest timer',
        channelDescription: 'Tells you when your rest between sets is over',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
    final when = tz.TZDateTime.now(tz.UTC).add(after);
    Future<void> schedule(AndroidScheduleMode mode) => _plugin.zonedSchedule(
      id: _restId,
      scheduledDate: when,
      notificationDetails: details,
      androidScheduleMode: mode,
      title: 'Rest over 💪',
      body: 'Next: $nextUp',
    );
    try {
      await schedule(AndroidScheduleMode.exactAllowWhileIdle);
    } catch (_) {
      // Exact alarms not permitted on this Android device: fall back.
      await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  Future<void> cancelRest() => _guard(() async {
    if (_ready) await _plugin.cancel(id: _restId);
  });
}
