import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subscription.dart';
import '../state/subscription_store.dart';
import '../utils/billing_dates.dart';
import '../utils/format.dart';
import '../widgets/service_avatar.dart';
import 'add_subscription_screen.dart';
import 'subscription_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<SubscriptionStore>();
    final subs = store.subscriptions;

    return Scaffold(
      appBar: AppBar(title: const Text('Abonelik Bekçisi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddSubscriptionScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Abonelik ekle'),
      ),
      body: !store.loaded
          ? const Center(child: CircularProgressIndicator())
          : subs.isEmpty
              ? const _EmptyState()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    _SummaryCard(store: store, count: subs.length),
                    const SizedBox(height: 20),
                    Text('Yaklaşan ödemeler',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    for (final s in subs) _SubscriptionTile(sub: s),
                  ],
                ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final SubscriptionStore store;
  final int count;
  const _SummaryCard({required this.store, required this.count});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      elevation: 0,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bu ay ödediğin',
                style: text.bodyMedium?.copyWith(color: scheme.onPrimaryContainer)),
            const SizedBox(height: 4),
            Text(tl(store.monthlyTotal),
                style: text.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700, color: scheme.onPrimaryContainer)),
            const SizedBox(height: 4),
            Text('Yılda ${tlShort(store.yearlyTotal)} · $count abonelik',
                style: text.bodyMedium?.copyWith(color: scheme.onPrimaryContainer)),
            if (store.trialCount > 0) ...[
              const SizedBox(height: 12),
              Chip(
                avatar: const Icon(Icons.timer_outlined, size: 18),
                label: Text('${store.trialCount} deneme süresi devam ediyor'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SubscriptionTile extends StatelessWidget {
  final Subscription sub;
  const _SubscriptionTile({required this.sub});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final next = sub.nextPayment(now);
    final days = daysUntil(next, now);
    final trial = sub.isInTrial(now);
    final scheme = Theme.of(context).colorScheme;
    final soon = days <= 3;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: ServiceAvatar(name: sub.name, catalogId: sub.catalogId),
        title: Text(sub.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          trial
              ? 'Deneme bitiyor: ${shortDate(next)} · ${inDaysText(days)}'
              : '${shortDate(next)} · ${inDaysText(days)}',
          style: TextStyle(
            color: soon ? scheme.error : null,
            fontWeight: soon ? FontWeight.w600 : null,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(tl(sub.price), style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(sub.cycle.label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SubscriptionFormScreen.edit(existing: sub),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.savings_outlined,
                size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text('Aboneliklerini ekle',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'Netflix, Spotify, iCloud... Hepsini ekle, ödeme gününden '
              've deneme süresi bitmeden önce haber verelim.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
