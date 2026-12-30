import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../models/expense.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Widget _card(String title, String value) {
    return Card(
      child: ListTile(title: Text(title), trailing: Text(value)),
    );
  }

  // Insurance, warranty and service dates falling in the next 30 days.
  List<({String title, DateTime date})> _upcoming() {
    final today = DateUtils.dateOnly(DateTime.now());
    final limit = DateTime(today.year, today.month, today.day + 30);
    final names = {for (final a in AppStore.assets) a.id: a.name};

    final all = [
      for (final p in AppStore.policies)
        (title: '${names[p.assetId]}: Insurance expiry', date: p.expiryDate),
      for (final w in AppStore.warranties)
        (title: '${names[w.assetId]}: Warranty expiry', date: w.expiryDate),
      for (final s in AppStore.services)
        if (s.nextDueDate != null)
          (title: '${names[s.assetId]}: Service due', date: s.nextDueDate!),
    ];

    return all
        .where((e) => !e.date.isBefore(today) && !e.date.isAfter(limit))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    var total = 0.0;
    var thisMonth = 0.0;
    final byType = <ExpenseType, double>{};

    for (final e in AppStore.expenses) {
      total += e.amount;
      if (e.date.year == now.year && e.date.month == now.month) {
        thisMonth += e.amount;
      }
      byType[e.type] = (byType[e.type] ?? 0) + e.amount;
    }

    final upcoming = _upcoming();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card('Total assets', '${AppStore.assets.length}'),
        _card('Total cost of ownership', '₹${total.toStringAsFixed(2)}'),
        _card('Spent this month', '₹${thisMonth.toStringAsFixed(2)}'),
        const SizedBox(height: 16),
        const Text('Due in the next 30 days'),
        if (upcoming.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Nothing due soon.'),
          ),
        for (final item in upcoming)
          _card(
            item.title,
            '${item.date.day}/${item.date.month}/${item.date.year}',
          ),
        const SizedBox(height: 16),
        const Text('Spending by type'),
        if (byType.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No expenses yet.'),
          ),
        for (final entry in byType.entries)
          _card(entry.key.label, '₹${entry.value.toStringAsFixed(2)}'),
      ],
    );
  }
}