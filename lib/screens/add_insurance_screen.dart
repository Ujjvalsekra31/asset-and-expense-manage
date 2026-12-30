import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../models/insurance.dart';

class AddInsuranceScreen extends StatefulWidget {
  const AddInsuranceScreen({super.key, required this.assetId});

  final String assetId;

  @override
  State<AddInsuranceScreen> createState() => _AddInsuranceScreenState();
}

class _AddInsuranceScreenState extends State<AddInsuranceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _provider = TextEditingController();
  final _number = TextEditingController();
  final _premium = TextEditingController();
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

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  String? _checkPremium(String? value) {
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
    final number = _number.text.trim();
    final duplicate = AppStore.policiesFor(widget.assetId).any(
          (p) =>
      p.provider == provider &&
          p.policyNumber == number &&
          p.startDate == start,
    );
    if (duplicate) {
      _showMessage('This policy is already added');
      return;
    }
    AppStore.addPolicy(
      InsurancePolicy(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        assetId: widget.assetId,
        provider: provider,
        policyNumber: number,
        startDate: start,
        expiryDate: expiry,
        premiumAmount: double.tryParse(_premium.text.trim()),
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _provider.dispose();
    _number.dispose();
    _premium.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Insurance')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _provider,
              decoration: const InputDecoration(labelText: 'Provider'),
              validator: _required,
            ),
            TextFormField(
              controller: _number,
              decoration: const InputDecoration(labelText: 'Policy number'),
              validator: _required,
            ),
            TextFormField(
              controller: _premium,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Premium paid ₹ (optional)',
              ),
              validator: _checkPremium,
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
