import 'package:flutter/material.dart';

import '../data/catalog.dart';

/// Logo yerine renkli baş harf. Gerçek logolar lisans gerektirir, sonra eklenir.
class ServiceAvatar extends StatelessWidget {
  final String name;
  final String? catalogId;
  final double size;

  const ServiceAvatar({super.key, required this.name, this.catalogId, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final service = catalogById(catalogId);
    final color = service?.color ?? Theme.of(context).colorScheme.primary;
    final initials = service?.initials ??
        (name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase());
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}
