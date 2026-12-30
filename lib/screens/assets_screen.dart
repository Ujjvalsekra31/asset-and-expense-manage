import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import 'add_asset_screen.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  Future<void> _openAdd() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddAssetScreen()),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final assets = AppStore.assets;
    return Scaffold(
      body: assets.isEmpty
          ? const Center(child: Text('No assets yet. Tap + to add one.'))
          : ListView.builder(
        itemCount: assets.length,
        itemBuilder: (context, i) {
          final asset = assets[i];
          return ListTile(
            title: Text(asset.name),
            subtitle: Text(asset.category.label),
            trailing: Text(
              'TCO ₹${AppStore.tco(asset.id).toStringAsFixed(2)}',
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAdd,
        child: const Icon(Icons.add),
      ),
    );
  }
}
