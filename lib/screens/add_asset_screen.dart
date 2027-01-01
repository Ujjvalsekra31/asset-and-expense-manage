import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../models/asset.dart';

class AddAssetScreen extends StatefulWidget {
  const AddAssetScreen({super.key, this.asset});

  // Null means a new asset, otherwise this asset is edited.
  final Asset? asset;

  @override
  State<AddAssetScreen> createState() => _AddAssetScreenState();
}

class _AddAssetScreenState extends State<AddAssetScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.asset?.name);
  final _price = TextEditingController();
  late AssetCategory _category =
      widget.asset?.category ?? AssetCategory.electronics;
  late DateTime? _date = widget.asset?.purchaseDate;

  bool get _isEdit => widget.asset != null;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_isEdit) {
      final updated = AppStore.updateAsset(
        widget.asset!,
        name: _name.text.trim(),
        category: _category,
        date: _date,
      );
      Navigator.pop(context, updated);
      return;
    }
    AppStore.createAsset(
      name: _name.text.trim(),
      category: _category,
      date: _date,
      price: double.tryParse(_price.text.trim()),
    );
    Navigator.pop(context);
  }

  String? _checkPrice(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final valid = RegExp(r'^\d{1,10}(\.\d{1,2})?$').hasMatch(text);
    return valid && double.parse(text) > 0 ? null : 'Enter a valid price';
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Asset' : 'Add Asset')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Asset name'),
              validator: (v) =>
              v == null || v.trim().isEmpty ? 'Enter a name' : null,
            ),
            DropdownButtonFormField<AssetCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final c in AssetCategory.values)
                  DropdownMenuItem(value: c, child: Text(c.label)),
              ],
              onChanged: (c) => _category = c!,
            ),
            if (!_isEdit)
              TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Purchase price ₹ (incl. tax, optional)',
                ),
                validator: _checkPrice,
              ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _pickDate,
              child: Text(
                _date == null
                    ? 'Select purchase date'
                    : '${_date!.day}/${_date!.month}/${_date!.year}',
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