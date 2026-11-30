import 'package:flutter/material.dart';

/// Hazır listede görünen servis. Fiyat bilerek yok: kullanıcı kendi faturasındaki
/// tutarı girer. Güncel fiyat tablosu Faz 3'te backend'den gelecek.
class CatalogService {
  final String id;
  final String name;
  final String category;
  final Color color;

  const CatalogService(this.id, this.name, this.category, this.color);

  /// Logo gelene kadar avatar'da gösterilecek harf(ler).
  String get initials {
    final parts = name.split(RegExp(r'[\s+]+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}

const categories = ['Video', 'Müzik', 'Bulut', 'Oyun', 'Yazılım', 'Spor', 'Diğer'];

const catalog = <CatalogService>[
  // Video
  CatalogService('netflix', 'Netflix', 'Video', Color(0xFFE50914)),
  CatalogService('disney', 'Disney+', 'Video', Color(0xFF113CCF)),
  CatalogService('prime', 'Amazon Prime', 'Video', Color(0xFF00A8E1)),
  CatalogService('youtube_premium', 'YouTube Premium', 'Video', Color(0xFFFF0000)),
  CatalogService('hbo_max', 'HBO Max', 'Video', Color(0xFF5822B4)),
  CatalogService('tod', 'TOD', 'Video', Color(0xFF6C2BD9)),
  CatalogService('exxen', 'Exxen', 'Video', Color(0xFFF7C600)),
  CatalogService('gain', 'Gain', 'Video', Color(0xFF00C389)),
  CatalogService('tabii', 'tabii', 'Video', Color(0xFF1E88E5)),
  CatalogService('mubi', 'MUBI', 'Video', Color(0xFF001489)),
  // Müzik
  CatalogService('spotify', 'Spotify', 'Müzik', Color(0xFF1DB954)),
  CatalogService('apple_music', 'Apple Music', 'Müzik', Color(0xFFFA243C)),
  CatalogService('youtube_music', 'YouTube Music', 'Müzik', Color(0xFFFF0000)),
  CatalogService('fizy', 'fizy', 'Müzik', Color(0xFFFFC900)),
  CatalogService('deezer', 'Deezer', 'Müzik', Color(0xFFA238FF)),
  // Bulut
  CatalogService('icloud', 'iCloud+', 'Bulut', Color(0xFF3693F3)),
  CatalogService('google_one', 'Google One', 'Bulut', Color(0xFF4285F4)),
  CatalogService('dropbox', 'Dropbox', 'Bulut', Color(0xFF0061FF)),
  // Oyun
  CatalogService('ps_plus', 'PlayStation Plus', 'Oyun', Color(0xFF003791)),
  CatalogService('xbox_gp', 'Xbox Game Pass', 'Oyun', Color(0xFF107C10)),
  // Yazılım
  CatalogService('chatgpt', 'ChatGPT Plus', 'Yazılım', Color(0xFF10A37F)),
  CatalogService('claude', 'Claude Pro', 'Yazılım', Color(0xFFD97757)),
  CatalogService('ms365', 'Microsoft 365', 'Yazılım', Color(0xFFD83B01)),
  CatalogService('adobe', 'Adobe Creative Cloud', 'Yazılım', Color(0xFFFA0F00)),
  CatalogService('canva', 'Canva Pro', 'Yazılım', Color(0xFF00C4CC)),
  CatalogService('duolingo', 'Duolingo Super', 'Yazılım', Color(0xFF58CC02)),
  // Spor
  CatalogService('gym', 'Spor salonu', 'Spor', Color(0xFF455A64)),
];

CatalogService? catalogById(String? id) {
  if (id == null) return null;
  for (final s in catalog) {
    if (s.id == id) return s;
  }
  return null;
}
