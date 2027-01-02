import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../models/asset.dart';
import '../models/expense.dart';
import 'add_asset_screen.dart';
import 'add_expense_screen.dart';
import 'add_insurance_screen.dart';
import 'add_service_screen.dart';
import 'add_warranty_screen.dart';

class AssetDetailScreen extends StatefulWidget {
  const AssetDetailScreen({super.key, required this.asset});

  final Asset asset;

  @override
  State<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  late Asset _asset = widget.asset;

  Future<void> _edit() async {
    final updated = await Navigator.push<Asset>(
      context,
      MaterialPageRoute(builder: (_) => AddAssetScreen(asset: _asset)),
    );
    if (updated != null && mounted) setState(() => _asset = updated);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete asset?'),
        content: const Text(
          'Its expenses, insurance, warranty and service records '
              'will also be deleted.',
        ),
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
    AppStore.deleteAsset(_asset.id);
    Navigator.pop(context);
  }

  String _format(DateTime d) => '${d.day}/${d.month}/${d.year}';

  String _money(double amount) => '₹${amount.toStringAsFixed(2)}';

  Future<void> _open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    if (!mounted) return;
    // Reload the asset, because an expense can change its purchase date.
    setState(() {
      _asset = AppStore.assets.firstWhere(
            (a) => a.id == _asset.id,
        orElse: () => _asset,
      );
    });
  }

  Widget _empty(String text) {
    return Padding(padding: const EdgeInsets.all(16), child: Text(text));
  }

  @override
  Widget build(BuildContext context) {
    final asset = _asset;
    final policies = AppStore.policiesFor(asset.id);
    final warranties = AppStore.warrantiesFor(asset.id);
    final services = AppStore.servicesFor(asset.id);
    final expenses = AppStore.expenses
        .where((e) => e.assetId == asset.id)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    var price = 'Not added';
    for (final e in expenses) {
      if (e.type == ExpenseType.purchase) price = _money(e.amount);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(asset.name),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _edit),
          IconButton(icon: const Icon(Icons.delete), onPressed: _delete),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Category'),
            trailing: Text(asset.category.label),
          ),
          ListTile(
            title: const Text('Purchase date'),
            trailing: Text(
              asset.purchaseDate == null
                  ? 'Not added'
                  : _format(asset.purchaseDate!),
            ),
          ),
          ListTile(title: const Text('Purchase price'), trailing: Text(price)),
          ListTile(
            title: const Text('Total cost of ownership'),
            trailing: Text(_money(AppStore.tco(asset.id))),
          ),
          const Divider(),
          const Text('Expenses'),
          if (expenses.isEmpty) _empty('No expenses added yet.'),
          for (final e in expenses)
            Card(
              child: ListTile(
                onTap: () => _open(AddExpenseScreen(expense: e)),
                title: Text(e.type.label),
                subtitle: Text(_format(e.date)),
                trailing: Text(_money(e.amount)),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _open(AddExpenseScreen(assetId: asset.id)),
            child: const Text('Add expense'),
          ),
          const Divider(),
          const Text('Insurance'),
          if (policies.isEmpty) _empty('No insurance added yet.'),
          for (final p in policies)
            Card(
              child: ListTile(
                onTap: () => _open(
                  AddInsuranceScreen(assetId: asset.id, policy: p),
                ),
                title: Text('${p.provider} • ${p.policyNumber}'),
                subtitle: Text(
                  '${_format(p.startDate)} to ${_format(p.expiryDate)}',
                ),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _open(AddInsuranceScreen(assetId: asset.id)),
            child: const Text('Add insurance'),
          ),
          const Divider(),
          const Text('Warranty'),
          if (warranties.isEmpty) _empty('No warranty added yet.'),
          for (final w in warranties)
            Card(
              child: ListTile(
                onTap: () => _open(
                  AddWarrantyScreen(assetId: asset.id, warranty: w),
                ),
                title: Text(
                  w.provider == null
                      ? w.type.label
                      : '${w.type.label} • ${w.provider}',
                ),
                subtitle: Text(
                  '${_format(w.startDate)} to ${_format(w.expiryDate)}',
                ),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _open(AddWarrantyScreen(assetId: asset.id)),
            child: const Text('Add warranty'),
          ),
          const Divider(),
          const Text('Service'),
          if (services.isEmpty) _empty('No service logged yet.'),
          for (final s in services)
            Card(
              child: ListTile(
                onTap: () => _open(
                  AddServiceScreen(assetId: asset.id, record: s),
                ),
                title: Text(
                  s.provider == null
                      ? s.type.label
                      : '${s.type.label} • ${s.provider}',
                ),
                subtitle: Text(
                  s.nextDueDate == null
                      ? _format(s.serviceDate)
                      : '${_format(s.serviceDate)} • '
                      'Next due ${_format(s.nextDueDate!)}',
                ),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _open(AddServiceScreen(assetId: asset.id)),
            child: const Text('Log service'),
          ),
        ],
      ),
    );
  }
}