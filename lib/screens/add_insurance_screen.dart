import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../models/insurance.dart';

class AddInsuranceScreen extends StatefulWidget {
  const AddInsuranceScreen({super.key, required this.assetId, this.policy});

  final String assetId;

  // Null means a new policy, otherwise this policy is edited.
  final InsurancePolicy? policy;

  @override
  State<AddInsuranceScreen> createState() => _AddInsuranceScreenState();
}

class _AddInsuranceScreenState extends State<AddInsuranceScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _provider = TextEditingController(text: widget.policy?.provider);
  late final _number = TextEditingController(
    text: widget.policy?.policyNumber,
  );
  late final _premium = TextEditingController(
    text: widget.policy == null
        ? null
        : AppStore.linkedAmount(widget.policy!)?.toStringAsFixed(2),
  );
  late DateTime? _start = widget.policy?.startDate;
  late DateTime? _expiry = widget.policy?.expiryDate;

  bool get _isEdit => widget.policy != null;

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
      p != widget.policy &&
          p.provider == provider &&
          p.policyNumber == number &&
          p.startDate == start,
    );
    if (duplicate) {
      _showMessage('This policy is already added');
      return;
    }
    final policy = InsurancePolicy(
      id: widget.policy?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      assetId: widget.assetId,
      provider: provider,
      policyNumber: number,
      startDate: start,
      expiryDate: expiry,
      premiumAmount: double.tryParse(_premium.text.trim()),
    );
    if (_isEdit) {
      AppStore.updatePolicy(widget.policy!, policy);
    } else {
      AppStore.addPolicy(policy);
    }
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete insurance?'),
        content: const Text('Its premium expense will also be deleted.'),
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
    AppStore.deletePolicy(widget.policy!);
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
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Insurance' : 'Add Insurance'),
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