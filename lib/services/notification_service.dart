import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Schedules the "rest is over" banner. A scheduled local notification fires
/// even when the app is in the background or the phone is locked.
const signUpReminderTitle = 'Your progress is only on this phone';
const signUpReminderBody =
    'If your phone is lost, broken or reset, what you logged may be gone for good. Create a free account – '
    'with the AI coach subscription it is also backed up in the cloud.';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  static const _restId = 1001;
  static const _restSoonId = 1002;
  static const _checkInId = 2001;
  static const _coachId = 3001;
  static const _signUpId = 4001;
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
    await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
      alert: true,
      sound: true,
    );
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
    // Time-sensitive alerts also reach a paired Apple Watch when the phone
    // is locked or in a pocket.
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
    Future<void> at(int id, Duration delay, String title, String body) async {
      final when = tz.TZDateTime.now(tz.UTC).add(delay);
      Future<void> schedule(AndroidScheduleMode mode) => _plugin.zonedSchedule(
        id: id,
        scheduledDate: when,
        notificationDetails: details,
        androidScheduleMode: mode,
        title: title,
        body: body,
      );
      try {
        await schedule(AndroidScheduleMode.exactAllowWhileIdle);
      } catch (_) {
        // Exact alarms not permitted on this Android device: fall back.
        await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
      }
    }

    await _plugin.cancel(id: _restSoonId);
    if (after > const Duration(seconds: 6)) {
      await at(_restSoonId, after - const Duration(seconds: 3), '3… 2… 1…', 'Get ready: $nextUp');
    }
    await at(_restId, after, 'Go! Rest is over 💪', 'Next: $nextUp');
  }

  Future<void> cancelRest() => _guard(() async {
    if (!_ready) return;
    await _plugin.cancel(id: _restId);
    await _plugin.cancel(id: _restSoonId);
  });

  static const _remindersDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Weekly check-in reminders and coach replies',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(presentAlert: true, presentBanner: true, presentSound: true),
  );

  /// Repeats every week on [weekday] (1 = Monday) at [hour]:[minute] local time.
  ///
  /// The time is converted to UTC once, so after a daylight-saving change it
  /// can be an hour off until the reminder is saved again (opening the app
  /// re-schedules it). Production: send it from the backend via FCM.
  Future<void> scheduleWeeklyCheckIn({required int weekday, required int hour, required int minute}) =>
      _guard(() async {
        await init();
        final now = DateTime.now();
        var next = DateTime(now.year, now.month, now.day, hour, minute);
        while (next.weekday != weekday || !next.isAfter(now)) {
          next = next.add(const Duration(days: 1));
        }
        await _plugin.zonedSchedule(
          id: _checkInId,
          scheduledDate: tz.TZDateTime.from(next.toUtc(), tz.UTC),
          notificationDetails: _remindersDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          title: 'Weekly check-in time 📸',
          body: 'Weigh in, measure, take your front, side and back photos. Your coach is waiting!',
        );
      });

  Future<void> cancelWeeklyCheckIn() => _guard(() async {
    await init();
    await _plugin.cancel(id: _checkInId);
  });

  /// Guests: every week, a reminder that their data exists only on this
  /// phone. [first] is when it fires first; then the same weekday and time.
  Future<void> scheduleSignUpReminder(DateTime first) => _guard(() async {
    await init();
    await _plugin.zonedSchedule(
      id: _signUpId,
      scheduledDate: tz.TZDateTime.from(first.toUtc(), tz.UTC),
      notificationDetails: _remindersDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      title: signUpReminderTitle,
      body: signUpReminderBody,
    );
  });

  Future<void> cancelSignUpReminder() => _guard(() async {
    await init();
    await _plugin.cancel(id: _signUpId);
  });

  Future<void> showCoachReply(String preview) => _guard(() async {
    await init();
    await _plugin.show(
      id: _coachId,
      title: 'Your coach replied to your check-in',
      body: preview,
      notificationDetails: _remindersDetails,
    );
  });
}
