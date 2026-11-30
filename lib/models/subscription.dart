import '../utils/billing_dates.dart';

enum BillingCycle { weekly, monthly, yearly }

extension BillingCycleLabel on BillingCycle {
  String get label => switch (this) {
        BillingCycle.weekly => 'Haftalık',
        BillingCycle.monthly => 'Aylık',
        BillingCycle.yearly => 'Yıllık',
      };
}

/// Kullanıcının eklediği tek bir abonelik.
class Subscription {
  final String id;
  final String name;

  /// Katalogdan seçildiyse servisin id'si (ör. "netflix"). Elle eklenenlerde null.
  final String? catalogId;
  final String category;
  final double price; // TL, her dönem için
  final BillingCycle cycle;

  /// İlk ödeme (veya bir sonraki bilinen ödeme) tarihi. Sonraki tarihler buradan hesaplanır.
  final DateTime anchorDate;

  /// Free trial varsa bitiş tarihi.
  final DateTime? trialEndsAt;

  /// Kaç gün önce hatırlatılsın.
  final int remindDaysBefore;

  const Subscription({
    required this.id,
    required this.name,
    this.catalogId,
    required this.category,
    required this.price,
    required this.cycle,
    required this.anchorDate,
    this.trialEndsAt,
    this.remindDaysBefore = 1,
  });

  bool isInTrial(DateTime now) =>
      trialEndsAt != null && !dateOnly(trialEndsAt!).isBefore(dateOnly(now));

  /// Bir sonraki ödeme tarihi (bugün dahil).
  DateTime nextPayment(DateTime now) {
    // Trial sürüyorsa ilk ödeme trial bitince olur.
    if (isInTrial(now)) return dateOnly(trialEndsAt!);
    return nextBillingDate(anchorDate, cycle, now);
  }

  /// Aylık maliyet karşılığı (yıllık / 12, haftalık * 52 / 12).
  double get monthlyCost => switch (cycle) {
        BillingCycle.weekly => price * 52 / 12,
        BillingCycle.monthly => price,
        BillingCycle.yearly => price / 12,
      };

  Subscription copyWith({
    String? name,
    String? category,
    double? price,
    BillingCycle? cycle,
    DateTime? anchorDate,
    DateTime? trialEndsAt,
    bool clearTrial = false,
    int? remindDaysBefore,
  }) =>
      Subscription(
        id: id,
        name: name ?? this.name,
        catalogId: catalogId,
        category: category ?? this.category,
        price: price ?? this.price,
        cycle: cycle ?? this.cycle,
        anchorDate: anchorDate ?? this.anchorDate,
        trialEndsAt: clearTrial ? null : (trialEndsAt ?? this.trialEndsAt),
        remindDaysBefore: remindDaysBefore ?? this.remindDaysBefore,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'catalogId': catalogId,
        'category': category,
        'price': price,
        'cycle': cycle.name,
        'anchorDate': anchorDate.toIso8601String(),
        'trialEndsAt': trialEndsAt?.toIso8601String(),
        'remindDaysBefore': remindDaysBefore,
      };

  factory Subscription.fromJson(Map<String, dynamic> j) => Subscription(
        id: j['id'] as String,
        name: j['name'] as String,
        catalogId: j['catalogId'] as String?,
        category: j['category'] as String,
        price: (j['price'] as num).toDouble(),
        cycle: BillingCycle.values.byName(j['cycle'] as String),
        anchorDate: DateTime.parse(j['anchorDate'] as String),
        trialEndsAt: j['trialEndsAt'] == null
            ? null
            : DateTime.parse(j['trialEndsAt'] as String),
        remindDaysBefore: (j['remindDaysBefore'] as num?)?.toInt() ?? 1,
      );
}
