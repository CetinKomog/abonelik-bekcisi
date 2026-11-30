import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/subscription.dart';

/// Faz 1'de her şey cihazda kalır (KVKK açısından da en temiz başlangıç).
class StorageService {
  static const _key = 'subscriptions_v1';

  Future<List<Subscription>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Subscription.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Bozuk veri uygulamayı çökertmesin.
      return [];
    }
  }

  Future<void> save(List<Subscription> subs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(subs.map((s) => s.toJson()).toList()));
  }
}
