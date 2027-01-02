import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../models/service_record.dart';

class AddServiceScreen extends StatefulWidget {
  const AddServiceScreen({super.key, required this.assetId, this.record});

  final String assetId;

  // Null means a new record, otherwise this record is edited.
  final ServiceRecord? record;

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _provider = TextEditingController(text: widget.record?.provider);
  late final _description = TextEditingController(
    text: widget.record?.description,
  );
  late final _cost = TextEditingController(
    text: widget.record == null
        ? null
        : AppStore.linkedAmount(widget.record!)?.toStringAsFixed(2),
  );
  late ServiceType _type = widget.record?.type ?? ServiceType.maintenance;
  late DateTime _date = widget.record?.serviceDate ?? DateTime.now();
  late DateTime? _nextDue = widget.record?.nextDueDate;

  bool get _isEdit => widget.record != null;

  String _format(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Future<void> _pickServiceDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickNextDue() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextDue ?? DateTime.now(),
      firstDate: DateTime(1980),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _nextDue = picked);
  }

  String? _checkCost(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final valid = RegExp(r'^\d{1,10}(\.\d{1,2})?$').hasMatch(text);
    return valid && double.parse(text) > 0 ? null : 'Enter a valid amount';
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final nextDue = _nextDue;
    if (nextDue != null &&
        !DateUtils.dateOnly(nextDue).isAfter(DateUtils.dateOnly(_date))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Next due date must be after service date'),
        ),
      );
      return;
    }
    final provider = _provider.text.trim();
    final description = _description.text.trim();
    final record = ServiceRecord(
      assetId: widget.assetId,
      type: _type,
      serviceDate: _date,
      provider: provider.isEmpty ? null : provider,
      description: description.isEmpty ? null : description,
      nextDueDate: nextDue,
      cost: double.tryParse(_cost.text.trim()),
    );
    if (_isEdit) {
      AppStore.updateService(widget.record!, record);
    } else {
      AppStore.addService(record);
    }
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete service record?'),
        content: const Text('Its expense will also be deleted.'),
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
    AppStore.deleteService(widget.record!);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _provider.dispose();
    _description.dispose();
    _cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Service' : 'Log Service'),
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
            DropdownButtonFormField<ServiceType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Service type'),
              items: [
                for (final t in ServiceType.values)
                  DropdownMenuItem(value: t, child: Text(t.label)),
              ],
              onChanged: (t) => _type = t!,
            ),
            TextFormField(
              controller: _provider,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: 'Service provider (optional)',
              ),
            ),
            TextFormField(
              controller: _description,
              maxLength: 2000,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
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
              onPressed: _pickServiceDate,
              child: Text('Service date: ${_format(_date)}'),
            ),
            OutlinedButton(
              onPressed: _pickNextDue,
              child: Text(
                _nextDue == null
                    ? 'Select next due date (optional)'
                    : 'Next due: ${_format(_nextDue!)}',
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