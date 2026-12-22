import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/app_store.dart';

class NoticeService {
  NoticeService._();
  static final instance = NoticeService._();

  final FlutterLocalNotificationsPlugin plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const int dailyNudgeId = 7101;
  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'yalla_smart_nudges',
      'تذكيرات يلا دح الذكية',
      channelDescription: 'تذكيرات مذاكرة وتشجيع تتكيف مع نشاطك داخل التطبيق',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
    ),
  );

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await plugin.initialize(const InitializationSettings(android: android));
      await plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _initialized = true;
    } catch (_) {
      // Safe fallback on unsupported platforms or widget tests
    }
  }

  Future<void> show(String title, String body) async {
    if (!_initialized || !AppStore.instance.notificationsEnabled) return;
    try {
      await plugin.show(
        DateTime.now().millisecondsSinceEpoch & 0x0fffffff,
        title,
        body,
        _details,
      );
    } catch (_) {}
  }

  Future<void> scheduleEventReminder(
    String eventId,
    String title,
    DateTime startsAt,
  ) async {
    if (!_initialized || !AppStore.instance.notificationsEnabled) return;
    final remindAt = startsAt.subtract(const Duration(minutes: 30));
    if (remindAt.isBefore(DateTime.now())) return;
    try {
      final scheduled = tz.TZDateTime.from(remindAt, tz.local);
      await plugin.zonedSchedule(
        7200 + (eventId.hashCode & 0x0fffffff),
        'ميعادك قرب يا بطل 🐥',
        'فاضل 30 دقيقة على: $title',
        scheduled,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexact,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  Future<void> cancelEventReminder(String eventId) async {
    if (!_initialized) return;
    try {
      await plugin.cancel(7200 + (eventId.hashCode & 0x0fffffff));
    } catch (_) {}
  }

  Future<void> scheduleExamReminder(
    String examId,
    String title,
    DateTime examDate,
  ) async {
    if (!_initialized || !AppStore.instance.notificationsEnabled) return;
    final dayBefore = DateTime(examDate.year, examDate.month, examDate.day, 19, 0)
        .subtract(const Duration(days: 1));
    if (dayBefore.isBefore(DateTime.now())) return;
    try {
      final scheduled = tz.TZDateTime.from(dayBefore, tz.local);
      await plugin.zonedSchedule(
        8200 + (examId.hashCode & 0x0fffffff),
        'امتحان بكرة يا بطل 📚',
        'راجع أهم النقط النهارده لامتحان: $title',
        scheduled,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexact,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  Future<void> cancelExamReminder(String examId) async {
    if (!_initialized) return;
    try {
      await plugin.cancel(8200 + (examId.hashCode & 0x0fffffff));
    } catch (_) {}
  }

  // Fixes the duplicate `now` variable compile error from v1 and adds streak awareness.
  Future<void> syncSmartNudge(AppStore store) async {
    if (!_initialized) return;
    try {
      if (!store.notificationsEnabled) {
        await plugin.cancelAll();
        return;
      }
      final pending = store.pendingTasksCount;
      final localNow = DateTime.now();
      final last = DateTime.fromMillisecondsSinceEpoch(store.previousActiveAt);
      final inactiveDays = localNow.difference(last).inDays;
      final completedToday = store.completedTodayCount;

      String body;
      if (pending == 0) {
        body = 'مفيش مهام معلقة عندك 🎉 افتح يلا دح وحط هدف صغير جديد.';
      } else if (completedToday >= 3) {
        body =
            'أنت أنجزت $completedToday مهام النهارده! 🔥 خد راحة صغيرة، وبعدها قرر لو محتاج تكمل.';
      } else if (store.studyStreak >= 3) {
        body =
            'ستريك ${store.studyStreak} أيام شغال 🔥 متخليهوش يقع! عندك $pending مهام مستنياك.';
      } else if (inactiveDays >= 2) {
        body = 'وحشتنا! 🐥 عندك $pending مهام مستنياك. نبدأ بحاجة بسيطة؟';
      } else if (pending >= 5) {
        body =
            'عندك $pending مهام لسه مخلصتش. اختار واحدة بس وابدأ، والباقي علينا خطوة خطوة.';
      } else if (pending == 1) {
        body = 'فاضلك مهمة واحدة! 💗 تقدر تخلصها النهارده وتريح دماغك.';
      } else {
        body = 'عندك $pending مهام مستنياك. خد ${store.focusMinutes} دقيقة تركيز وابدأ بأهم واحدة.';
      }

      final parts = store.wakeTime.split(':');
      final hour = int.tryParse(parts.first) ?? 7;
      final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
      final tzNow = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(tz.local, tzNow.year, tzNow.month, tzNow.day, hour, minute);
      if (!scheduled.isAfter(tzNow)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      await plugin.zonedSchedule(
        dailyNudgeId,
        '${store.nickname} بيفكّرك 🐥',
        body,
        scheduled,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexact,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }
}
