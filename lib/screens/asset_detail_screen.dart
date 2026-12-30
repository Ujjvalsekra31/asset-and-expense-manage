import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../models/asset.dart';
import 'add_insurance_screen.dart';
import 'add_warranty_screen.dart';

class AssetDetailScreen extends StatefulWidget {
  const AssetDetailScreen({super.key, required this.asset});

  final Asset asset;

  @override
  State<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  String _format(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Future<void> _open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final asset = widget.asset;
    final policies = AppStore.policiesFor(asset.id);
    final warranties = AppStore.warrantiesFor(asset.id);

    return Scaffold(
      appBar: AppBar(title: Text(asset.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Category'),
            trailing: Text(asset.category.label),
          ),
          ListTile(
            title: const Text('Total cost of ownership'),
            trailing: Text('₹${AppStore.tco(asset.id).toStringAsFixed(2)}'),
          ),
          const Divider(),
          const Text('Insurance'),
          if (policies.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No insurance added yet.'),
            ),
          for (final p in policies)
            Card(
              child: ListTile(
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
          if (warranties.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No warranty added yet.'),
            ),
          for (final w in warranties)
            Card(
              child: ListTile(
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
        ],
      ),
    );
  }
}