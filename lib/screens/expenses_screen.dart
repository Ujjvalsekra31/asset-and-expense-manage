import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../models/expense.dart';
import 'add_expense_screen.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  // Opens the form to add a new expense, or to edit the given one.
  Future<void> _openForm([Expense? expense]) async {
    if (AppStore.assets.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Add an asset first')));
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddExpenseScreen(expense: expense)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final expenses = [...AppStore.expenses]
      ..sort((a, b) => b.date.compareTo(a.date));
    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final names = {for (final a in AppStore.assets) a.id: a.name};

    return Scaffold(
      body: expenses.isEmpty
          ? const Center(child: Text('No expenses yet. Tap + to add one.'))
          : Column(
        children: [
          ListTile(
            title: const Text('Total spent'),
            trailing: Text('₹${total.toStringAsFixed(2)}'),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: expenses.length,
              itemBuilder: (context, i) {
                final e = expenses[i];
                return ListTile(
                  onTap: () => _openForm(e),
                  title: Text(e.type.label),
                  subtitle: Text(
                    '${names[e.assetId]} • '
                        '${e.date.day}/${e.date.month}/${e.date.year}',
                  ),
                  trailing: Text('₹${e.amount.toStringAsFixed(2)}'),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}