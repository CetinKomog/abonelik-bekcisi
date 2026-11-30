import 'package:abonelik_bekcisi/models/subscription.dart';
import 'package:abonelik_bekcisi/screens/subscription_form_screen.dart';
import 'package:abonelik_bekcisi/utils/billing_dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('nextBillingDate', () {
    test('gelecekteki anchor aynen döner', () {
      expect(
        nextBillingDate(DateTime(2026, 12, 10), BillingCycle.monthly, DateTime(2026, 11, 29)),
        DateTime(2026, 12, 10),
      );
    });

    test('bugün ödeme günüyse bugün döner', () {
      expect(
        nextBillingDate(DateTime(2026, 1, 29), BillingCycle.monthly, DateTime(2026, 11, 29, 15)),
        DateTime(2026, 11, 29),
      );
    });

    test('aylık: geçmiş anchor bir sonraki aya kayar', () {
      expect(
        nextBillingDate(DateTime(2026, 3, 15), BillingCycle.monthly, DateTime(2026, 11, 20)),
        DateTime(2026, 12, 15),
      );
    });

    test('aylık: 31 çeken abonelik Şubat\'ta ayın son günü, Mart\'ta tekrar 31', () {
      final a = DateTime(2026, 1, 31);
      expect(nextBillingDate(a, BillingCycle.monthly, DateTime(2026, 2, 1)), DateTime(2026, 2, 28));
      expect(nextBillingDate(a, BillingCycle.monthly, DateTime(2026, 3, 1)), DateTime(2026, 3, 31));
    });

    test('yıllık: 29 Şubat artık olmayan yılda 28 Şubat', () {
      expect(
        nextBillingDate(DateTime(2024, 2, 29), BillingCycle.yearly, DateTime(2026, 1, 1)),
        DateTime(2026, 2, 28),
      );
    });

    test('yıllık: bu yılın tarihi geçtiyse seneye', () {
      expect(
        nextBillingDate(DateTime(2025, 5, 1), BillingCycle.yearly, DateTime(2026, 6, 1)),
        DateTime(2027, 5, 1),
      );
    });

    test('haftalık', () {
      // 2026-11-02 Pazartesi; 29 Kasım'dan sonraki ilk Pazartesi 30 Kasım.
      expect(
        nextBillingDate(DateTime(2026, 11, 2), BillingCycle.weekly, DateTime(2026, 11, 29)),
        DateTime(2026, 11, 30),
      );
    });
  });

  group('Subscription', () {
    test('trial sürerken sonraki ödeme trial bitişi ve toplama girmez', () {
      final s = Subscription(
        id: '1',
        name: 'Disney+',
        category: 'Video',
        price: 100,
        cycle: BillingCycle.monthly,
        anchorDate: DateTime(2026, 12, 3),
        trialEndsAt: DateTime(2026, 12, 3),
      );
      final now = DateTime(2026, 11, 29);
      expect(s.isInTrial(now), isTrue);
      expect(s.nextPayment(now), DateTime(2026, 12, 3));
      expect(s.isInTrial(DateTime(2026, 12, 4)), isFalse);
      expect(s.nextPayment(DateTime(2026, 12, 4)), DateTime(2027, 1, 3));
    });

    test('aylık maliyet', () {
      Subscription mk(BillingCycle c, double p) => Subscription(
          id: 'x', name: 'x', category: 'Diğer', price: p, cycle: c, anchorDate: DateTime(2026));
      expect(mk(BillingCycle.yearly, 1200).monthlyCost, 100);
      expect(mk(BillingCycle.weekly, 12).monthlyCost, 52);
    });

    test('JSON gidiş-dönüş', () {
      final s = Subscription(
        id: 'a', name: 'Spotify', catalogId: 'spotify', category: 'Müzik',
        price: 99.99, cycle: BillingCycle.monthly, anchorDate: DateTime(2026, 12, 1),
        remindDaysBefore: 3,
      );
      final back = Subscription.fromJson(s.toJson());
      expect(back.name, 'Spotify');
      expect(back.price, 99.99);
      expect(back.cycle, BillingCycle.monthly);
      expect(back.trialEndsAt, isNull);
      expect(back.remindDaysBefore, 3);
    });
  });

  group('parsePrice', () {
    test('Türkçe ve İngilizce yazım', () {
      expect(parsePrice('229,99'), 229.99);
      expect(parsePrice('1.299,99'), 1299.99);
      expect(parsePrice('79.99'), 79.99);
      expect(parsePrice('₺ 60'), 60);
      expect(parsePrice(''), isNull);
      expect(parsePrice('abc'), isNull);
    });
  });
}
