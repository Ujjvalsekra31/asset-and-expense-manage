import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../models/expense.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  String _assetId = AppStore.assets.first.id;
  ExpenseType _type = ExpenseType.maintenance;
  DateTime _date = DateTime.now();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  String? _checkAmount(String? value) {
    final text = value?.trim() ?? '';
    final valid = RegExp(r'^\d{1,10}(\.\d{1,2})?$').hasMatch(text);
    return valid && double.parse(text) > 0 ? null : 'Enter a valid amount';
  }

  String? _checkType(ExpenseType? type) {
    final duplicate =
        type == ExpenseType.purchase && AppStore.hasPurchase(_assetId);
    return duplicate ? 'Purchase is already added for this asset' : null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    AppStore.addExpense(
      Expense(
        assetId: _assetId,
        type: _type,
        amount: double.parse(_amount.text.trim()),
        date: _date,
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _assetId,
              decoration: const InputDecoration(labelText: 'Asset'),
              items: [
                for (final a in AppStore.assets)
                  DropdownMenuItem(value: a.id, child: Text(a.name)),
              ],
              onChanged: (id) => _assetId = id!,
            ),
            DropdownButtonFormField<ExpenseType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Expense type'),
              items: [
                // Insurance premiums need a policy, so they are added there.
                for (final t in ExpenseType.values)
                  if (t != ExpenseType.insurancePremium)
                    DropdownMenuItem(value: t, child: Text(t.label)),
              ],
              onChanged: (t) => _type = t!,
              validator: _checkType,
            ),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount ₹'),
              validator: _checkAmount,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _pickDate,
              child: Text('${_date.day}/${_date.month}/${_date.year}'),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}