import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../models/expense.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, this.expense, this.assetId});

  // Null means a new expense, otherwise this expense is edited.
  final Expense? expense;

  // Asset already chosen when the form is opened from its detail screen.
  final String? assetId;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.expense?.amount.toStringAsFixed(2),
  );
  late String _assetId =
      widget.expense?.assetId ?? widget.assetId ?? AppStore.assets.first.id;
  late ExpenseType _type = widget.expense?.type ?? ExpenseType.maintenance;
  late DateTime _date = widget.expense?.date ?? DateTime.now();

  bool get _isEdit => widget.expense != null;

  // Insurance premiums need a policy, so their type cannot be changed.
  List<ExpenseType> get _types =>
      widget.expense?.type == ExpenseType.insurancePremium
          ? [ExpenseType.insurancePremium]
          : [
        for (final t in ExpenseType.values)
          if (t != ExpenseType.insurancePremium) t,
      ];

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
    final duplicate = type == ExpenseType.purchase &&
        AppStore.hasPurchase(_assetId, except: widget.expense);
    return duplicate ? 'Purchase is already added for this asset' : null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final expense = Expense(
      assetId: _assetId,
      type: _type,
      amount: double.parse(_amount.text.trim()),
      date: _date,
    );
    if (_isEdit) {
      AppStore.updateExpense(widget.expense!, expense);
    } else {
      AppStore.addExpense(expense);
    }
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete expense?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    AppStore.deleteExpense(widget.expense!);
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
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Expense' : 'Add Expense'),
        actions: [
          if (_isEdit)
            IconButton(icon: const Icon(Icons.delete), onPressed: _delete),
        ],
      ),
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
              // The asset of an existing expense stays the same.
              onChanged: _isEdit ? null : (id) => _assetId = id!,
            ),
            DropdownButtonFormField<ExpenseType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Expense type'),
              items: [
                for (final t in _types)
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