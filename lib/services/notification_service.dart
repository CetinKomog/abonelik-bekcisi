import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/subscription.dart';
import '../utils/billing_dates.dart';
import '../utils/format.dart';

/// Ödeme ve trial hatırlatmalarını cihazda planlar.
///
/// Basit strateji: her değişiklikte hepsini iptal et, yeniden planla.
/// iOS en fazla 64 bekleyen bildirime izin verir, o yüzden her abonelik için
/// sadece sonraki birkaç ödeme planlanır; uygulama her açıldığında tazelenir.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  static const _paymentsPerSub = 3;
  static const _maxPending = 60;
  static const _hour = 10; // bildirim saati

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Ödeme hatırlatmaları',
      channelDescription: 'Abonelik ödemesi ve trial bitişi hatırlatmaları',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> init() async {
    tzdata.initializeTimeZones();
    // Hedef kitle Türkiye; Türkiye'de yaz saati yok, sabit bölge yeterli.
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ));
  }

  /// Android 13+ ve iOS'ta izin ister. İlk abonelik eklenince çağır.
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(
              alert: true, badge: true, sound: true) ??
          false;
    }
    return false;
  }

  Future<void> rescheduleAll(List<Subscription> subs) async {
    await _plugin.cancelAll();
    final now = DateTime.now();
    final reminders = <_Reminder>[];

    for (final s in subs) {
      // Trial bitişi: ücretli döneme geçmeden önce uyar.
      if (s.isInTrial(now)) {
        final end = dateOnly(s.trialEndsAt!);
        final days = s.remindDaysBefore < 1 ? 1 : s.remindDaysBefore;
        reminders.add(_Reminder(
          end.subtract(Duration(days: days)),
          '${s.name} deneme süren bitiyor',
          '${inDaysText(days)} ücretli döneme geçiyor: ${tl(s.price)}. '
              'Kullanmıyorsan şimdi iptal et.',
        ));
      }

      // Sonraki ödemeler.
      var from = now;
      for (var i = 0; i < _paymentsPerSub; i++) {
        final pay = i == 0 ? s.nextPayment(now) : nextBillingDate(s.anchorDate, s.cycle, from);
        from = pay.add(const Duration(days: 1));
        // Trial bitişi zaten yukarıda hatırlatıldı.
        if (s.trialEndsAt != null && pay == dateOnly(s.trialEndsAt!)) continue;
        reminders.add(_Reminder(
          pay.subtract(Duration(days: s.remindDaysBefore)),
          '${s.name} ödemesi ${inDaysText(s.remindDaysBefore)}',
          '${tl(s.price)} çekilecek (${shortDate(pay)}).',
        ));
      }
    }

    final nowTz = tz.TZDateTime.now(tz.local);
    final upcoming = reminders
        .map((r) => (r, tz.TZDateTime(tz.local, r.day.year, r.day.month, r.day.day, _hour)))
        .where((e) => e.$2.isAfter(nowTz))
        .toList()
      ..sort((a, b) => a.$2.compareTo(b.$2));

    var id = 0;
    for (final (r, at) in upcoming.take(_maxPending)) {
      await _plugin.zonedSchedule(
        id++,
        r.title,
        r.body,
        at,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }
}

class _Reminder {
  final DateTime day;
  final String title;
  final String body;
  _Reminder(this.day, this.title, this.body);
}
