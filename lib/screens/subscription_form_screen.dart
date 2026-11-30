import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../data/catalog.dart';
import '../models/subscription.dart';
import '../state/subscription_store.dart';
import '../utils/billing_dates.dart';
import '../utils/format.dart';
import '../widgets/service_avatar.dart';

/// "229,99" ve "1.299,99" gibi Türkçe yazımı da kabul eder.
double? parsePrice(String input) {
  var s = input.trim().replaceAll('₺', '').replaceAll(' ', '');
  if (s.isEmpty) return null;
  if (s.contains(',')) s = s.replaceAll('.', '').replaceAll(',', '.');
  final v = double.tryParse(s);
  return (v == null || v < 0) ? null : v;
}

class SubscriptionFormScreen extends StatefulWidget {
  final Subscription? existing;
  final CatalogService? service;
  final String initialName;

  const SubscriptionFormScreen.edit({super.key, required Subscription this.existing})
      : service = null,
        initialName = '';

  const SubscriptionFormScreen.fromCatalog({super.key, required CatalogService this.service})
      : existing = null,
        initialName = '';

  const SubscriptionFormScreen.custom({super.key, this.initialName = ''})
      : existing = null,
        service = null;

  @override
  State<SubscriptionFormScreen> createState() => _SubscriptionFormScreenState();
}

class _SubscriptionFormScreenState extends State<SubscriptionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late String _category;
  late BillingCycle _cycle;
  late DateTime _nextPayment;
  late bool _hasTrial;
  late DateTime _trialEnd;
  late int _remindDays;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;
  bool get _isCatalog =>
      widget.service != null || widget.existing?.catalogId != null;
  String? get _catalogId => widget.service?.id ?? widget.existing?.catalogId;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final e = widget.existing;
    _name = TextEditingController(
        text: e?.name ?? widget.service?.name ?? widget.initialName);
    _price = TextEditingController(
        text: e == null ? '' : e.price.toStringAsFixed(2).replaceAll('.', ','));
    _category = e?.category ?? widget.service?.category ?? 'Diğer';
    _cycle = e?.cycle ?? BillingCycle.monthly;
    _hasTrial = e?.isInTrial(now) ?? false;
    _trialEnd = e?.trialEndsAt ?? dateOnly(now).add(const Duration(days: 7));
    _nextPayment = e == null ? dateOnly(now) : e.nextPayment(now);
    _remindDays = e?.remindDaysBefore ?? 1;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDate(DateTime initial) {
    final today = dateOnly(DateTime.now());
    return showDatePicker(
      context: context,
      initialDate: initial.isBefore(today) ? today : initial,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 365 * 2)),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final store = context.read<SubscriptionStore>();
    final price = parsePrice(_price.text)!;
    // Trial varsa ilk ödeme trial bitince olur; sonraki ödemeler o günden sayılır.
    final anchor = _hasTrial ? _trialEnd : _nextPayment;

    final sub = Subscription(
      id: widget.existing?.id ?? const Uuid().v4(),
      name: _name.text.trim(),
      catalogId: _catalogId,
      category: _category,
      price: price,
      cycle: _cycle,
      anchorDate: dateOnly(anchor),
      trialEndsAt: _hasTrial ? dateOnly(_trialEnd) : null,
      remindDaysBefore: _remindDays,
    );
    await store.upsert(sub);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${widget.existing!.name} silinsin mi?'),
        content: const Text(
            'Bu sadece uygulamadan siler. Aboneliği servisin kendisinden iptal etmeyi unutma.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<SubscriptionStore>().remove(widget.existing!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Aboneliği düzenle' : 'Yeni abonelik'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Sil',
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _name,
                builder: (_, v, __) => ServiceAvatar(name: v.text, catalogId: _catalogId, size: 56),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _isCatalog
                    ? Text(_name.text, style: text.headlineSmall)
                    : TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Servis adı'),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Bir ad gir' : null,
                      ),
              ),
            ]),
            if (!_isCatalog) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [for (final c in categories) DropdownMenuItem(value: c, child: Text(c))],
                onChanged: (v) => setState(() => _category = v ?? 'Diğer'),
              ),
            ],
            const SizedBox(height: 24),
            TextFormField(
              controller: _price,
              decoration: const InputDecoration(
                labelText: 'Tutar',
                suffixText: '₺',
                helperText: 'Faturandaki tutarı gir',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              validator: (v) => parsePrice(v ?? '') == null ? 'Geçerli bir tutar gir' : null,
            ),
            const SizedBox(height: 24),
            Text('Ödeme sıklığı', style: text.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<BillingCycle>(
              segments: [
                for (final c in BillingCycle.values)
                  ButtonSegment(value: c, label: Text(c.label)),
              ],
              selected: {_cycle},
              onSelectionChanged: (s) => setState(() => _cycle = s.first),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Deneme süresindeyim'),
              subtitle: const Text('Bitmeden önce haber verelim'),
              value: _hasTrial,
              onChanged: (v) => setState(() => _hasTrial = v),
            ),
            if (_hasTrial)
              _DateRow(
                label: 'Deneme bitişi',
                date: _trialEnd,
                onTap: () async {
                  final d = await _pickDate(_trialEnd);
                  if (d != null) setState(() => _trialEnd = d);
                },
              )
            else
              _DateRow(
                label: 'Sonraki ödeme',
                date: _nextPayment,
                onTap: () async {
                  final d = await _pickDate(_nextPayment);
                  if (d != null) setState(() => _nextPayment = d);
                },
              ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: _remindDays,
              decoration: const InputDecoration(labelText: 'Hatırlatma'),
              items: const [
                DropdownMenuItem(value: 0, child: Text('Ödeme günü')),
                DropdownMenuItem(value: 1, child: Text('1 gün önce')),
                DropdownMenuItem(value: 2, child: Text('2 gün önce')),
                DropdownMenuItem(value: 3, child: Text('3 gün önce')),
                DropdownMenuItem(value: 7, child: Text('1 hafta önce')),
              ],
              onChanged: (v) => setState(() => _remindDays = v ?? 1),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              child: Text(_isEdit ? 'Kaydet' : 'Ekle'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  const _DateRow({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event_outlined),
      title: Text(label),
      subtitle: Text(longDate(date)),
      trailing: const Icon(Icons.edit_calendar_outlined),
      onTap: onTap,
    );
  }
}
