import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../models/warranty.dart';

class AddWarrantyScreen extends StatefulWidget {
  const AddWarrantyScreen({super.key, required this.assetId});

  final String assetId;

  @override
  State<AddWarrantyScreen> createState() => _AddWarrantyScreenState();
}

class _AddWarrantyScreenState extends State<AddWarrantyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _provider = TextEditingController();
  final _cost = TextEditingController();
  WarrantyType _type = WarrantyType.manufacturer;
  DateTime? _start;
  DateTime? _expiry;

  String _format(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Future<DateTime?> _pickDate(DateTime? current) {
    return showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(1980),
      lastDate: DateTime(2100),
    );
  }

  String? _checkCost(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final valid = RegExp(r'^\d{1,10}(\.\d{1,2})?$').hasMatch(text);
    return valid && double.parse(text) > 0 ? null : 'Enter a valid amount';
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text)));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final start = _start;
    final expiry = _expiry;
    if (start == null || expiry == null) {
      _showMessage('Select start and expiry dates');
      return;
    }
    if (expiry.isBefore(start)) {
      _showMessage('Expiry date cannot be before start date');
      return;
    }
    final provider = _provider.text.trim();
    AppStore.addWarranty(
      Warranty(
        assetId: widget.assetId,
        type: _type,
        startDate: start,
        expiryDate: expiry,
        provider: provider.isEmpty ? null : provider,
        cost: double.tryParse(_cost.text.trim()),
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _provider.dispose();
    _cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Warranty')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<WarrantyType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Warranty type'),
              items: [
                for (final t in WarrantyType.values)
                  DropdownMenuItem(value: t, child: Text(t.label)),
              ],
              onChanged: (t) => _type = t!,
            ),
            TextFormField(
              controller: _provider,
              decoration: const InputDecoration(
                labelText: 'Provider (optional)',
              ),
            ),
            TextFormField(
              controller: _cost,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Cost paid ₹ (optional)',
              ),
              validator: _checkCost,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async {
                final picked = await _pickDate(_start);
                if (picked != null && mounted) setState(() => _start = picked);
              },
              child: Text(
                _start == null
                    ? 'Select start date'
                    : 'Start: ${_format(_start!)}',
              ),
            ),
            OutlinedButton(
              onPressed: () async {
                final picked = await _pickDate(_expiry);
                if (picked != null && mounted) setState(() => _expiry = picked);
              },
              child: Text(
                _expiry == null
                    ? 'Select expiry date'
                    : 'Expiry: ${_format(_expiry!)}',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
