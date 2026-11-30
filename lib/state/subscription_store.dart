import 'package:flutter/foundation.dart';

import '../models/subscription.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

class SubscriptionStore extends ChangeNotifier {
  final StorageService _storage;
  final NotificationService _notifications;

  SubscriptionStore(this._storage, this._notifications);

  List<Subscription> _subs = [];
  bool _loaded = false;
  bool _askedPermission = false;

  bool get loaded => _loaded;

  /// Sonraki ödemeye göre sıralı.
  List<Subscription> get subscriptions {
    final now = DateTime.now();
    final list = [..._subs]
      ..sort((a, b) => a.nextPayment(now).compareTo(b.nextPayment(now)));
    return list;
  }

  /// Trial'daki abonelikler henüz para çekmediği için toplama girmez.
  double get monthlyTotal {
    final now = DateTime.now();
    return _subs
        .where((s) => !s.isInTrial(now))
        .fold(0.0, (sum, s) => sum + s.monthlyCost);
  }

  double get yearlyTotal => monthlyTotal * 12;

  int get trialCount {
    final now = DateTime.now();
    return _subs.where((s) => s.isInTrial(now)).length;
  }

  Future<void> load() async {
    _subs = await _storage.load();
    _loaded = true;
    notifyListeners();
    await _notifications.rescheduleAll(_subs);
  }

  Future<void> upsert(Subscription s) async {
    final i = _subs.indexWhere((e) => e.id == s.id);
    if (i == -1) {
      _subs.add(s);
    } else {
      _subs[i] = s;
    }
    await _persist();
    if (!_askedPermission) {
      _askedPermission = true;
      await _notifications.requestPermission();
    }
  }

  Future<void> remove(String id) async {
    _subs.removeWhere((e) => e.id == id);
    await _persist();
  }

  Future<void> _persist() async {
    notifyListeners();
    await _storage.save(_subs);
    await _notifications.rescheduleAll(_subs);
  }
}
