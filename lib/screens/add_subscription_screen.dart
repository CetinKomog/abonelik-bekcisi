import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../widgets/service_avatar.dart';
import 'subscription_form_screen.dart';

/// Hazır listeden servis seçme ekranı. Hedef: 10 saniyede abonelik eklemek.
class AddSubscriptionScreen extends StatefulWidget {
  const AddSubscriptionScreen({super.key});

  @override
  State<AddSubscriptionScreen> createState() => _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends State<AddSubscriptionScreen> {
  String _query = '';
  String? _category;

  List<CatalogService> get _filtered {
    final q = _query.trim().toLowerCase();
    return catalog.where((s) {
      if (_category != null && s.category != _category) return false;
      return q.isEmpty || s.name.toLowerCase().contains(q);
    }).toList();
  }

  void _open(SubscriptionFormScreen form) {
    // Form kaydedince doğrudan ana ekrana dönülsün diye bu ekranı değiştiriyoruz.
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => form));
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return Scaffold(
      appBar: AppBar(title: const Text('Abonelik ekle')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              autofocus: false,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Servis ara (Netflix, Spotify...)',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: const Text('Tümü'),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                ),
                for (final c in categories)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final s in items)
                  ListTile(
                    leading: ServiceAvatar(name: s.name, catalogId: s.id, size: 40),
                    title: Text(s.name),
                    subtitle: Text(s.category),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(SubscriptionFormScreen.fromCatalog(service: s)),
                  ),
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.edit_outlined)),
                  title: Text(_query.trim().isEmpty
                      ? 'Listede yok, elle ekle'
                      : '"${_query.trim()}" adıyla elle ekle'),
                  onTap: () => _open(SubscriptionFormScreen.custom(initialName: _query.trim())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
