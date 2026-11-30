import '../models/subscription.dart';

/// Saati atıp sadece gün bırakır.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// [anchor] tarihine [months] ay ekler. Gün o ayda yoksa ayın son gününe yaslar
/// (ör. 31 Ocak + 1 ay = 28/29 Şubat). Her zaman orijinal günden hesaplanır,
/// böylece 31'inde başlayan abonelik Mart'ta tekrar 31'ine döner.
DateTime addMonthsClamped(DateTime anchor, int months) {
  final total = anchor.year * 12 + (anchor.month - 1) + months;
  final year = total ~/ 12;
  final month = total % 12 + 1;
  final last = _daysInMonth(year, month);
  final day = anchor.day > last ? last : anchor.day;
  return DateTime(year, month, day);
}

int _daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day)
        .difference(DateTime.utc(a.year, a.month, a.day))
        .inDays;

/// [now] gününe eşit ya da ondan sonraki ilk ödeme tarihi.
DateTime nextBillingDate(DateTime anchor, BillingCycle cycle, DateTime now) {
  final a = dateOnly(anchor);
  final today = dateOnly(now);
  if (!a.isBefore(today)) return a;

  switch (cycle) {
    case BillingCycle.weekly:
      final days = _daysBetween(a, today);
      final weeks = (days + 6) ~/ 7; // yukarı yuvarla
      return DateTime(a.year, a.month, a.day + weeks * 7);
    case BillingCycle.monthly:
    case BillingCycle.yearly:
      final step = cycle == BillingCycle.monthly ? 1 : 12;
      final monthsDiff =
          (today.year - a.year) * 12 + (today.month - a.month);
      var n = (monthsDiff ~/ step) * step;
      var candidate = addMonthsClamped(a, n);
      while (candidate.isBefore(today)) {
        n += step;
        candidate = addMonthsClamped(a, n);
      }
      return candidate;
  }
}

/// Bugünden bu tarihe kaç gün kaldı (bugün = 0).
int daysUntil(DateTime target, DateTime now) => _daysBetween(now, target);
