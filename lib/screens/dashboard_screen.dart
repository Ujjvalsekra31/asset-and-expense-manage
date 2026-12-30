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

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card('Total assets', '${AppStore.assets.length}'),
        _card('Total cost of ownership', '₹${total.toStringAsFixed(2)}'),
        _card('Spent this month', '₹${thisMonth.toStringAsFixed(2)}'),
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
