import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../data/family_store.dart';
import '../models/asset.dart';
import '../models/entity.dart';
import '../models/expense.dart';
import 'asset_detail_screen.dart';
import 'share_screen.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  // Shows a dialog with one text field and returns the typed value.
  Future<String?> _ask({
    required String title,
    required String label,
    required String? Function(String text) check,
  }) {
    var value = '';
    final formKey = GlobalKey<FormState>();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: TextFormField(
            autofocus: true,
            autocorrect: false,
            maxLength: 30,
            decoration: InputDecoration(labelText: label),
            onChanged: (v) => value = v,
            validator: (v) => check(v?.trim() ?? ''),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, value.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _createFamily() async {
    final name = await _ask(
      title: 'Create family',
      label: 'Family name',
      check: (text) => text.isEmpty ? 'Enter a name' : null,
    );
    if (name != null && mounted) {
      setState(() => FamilyStore.createFamily(name));
    }
  }

  Future<void> _invite() async {
    final userId = await _ask(
      title: 'Add member',
      label: 'User ID',
      check: (text) {
        final id = text.toLowerCase();
        if (!RegExp(r'^[a-z][a-z0-9_]{3,29}$').hasMatch(id)) {
          return 'Enter a valid User ID';
        }
        return FamilyStore.isInvited(id) ? 'Already invited' : null;
      },
    );
    if (userId != null && mounted) {
      setState(() => FamilyStore.invite(userId.toLowerCase()));
    }
  }

  Future<void> _openShare() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ShareScreen()),
    );
    if (mounted) setState(() {});
  }

  // Opens the asset with its entity selected, so that editing works.
  Future<void> _openAsset(Entity entity, Asset asset) async {
    final selected = AppStore.selectedEntityId;
    AppStore.selectedEntityId = entity.id;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AssetDetailScreen(asset: asset)),
    );
    AppStore.selectedEntityId = selected;
    if (mounted) setState(() {});
  }

  // Expenses of an entity, without changing the selected entity.
  List<Expense> _expensesOf(Entity entity) {
    final selected = AppStore.selectedEntityId;
    AppStore.selectedEntityId = entity.id;
    final expenses = AppStore.expenses;
    AppStore.selectedEntityId = selected;
    return expenses;
  }

  // Entities shared with the family, shown with the owner's name.
  List<Widget> _sharedCards() {
    final cards = <Widget>[];
    for (final entity in AppStore.entities) {
      final share = FamilyStore.shareFor(entity.id);
      if (!share.isShared) continue;
      final assets = FamilyStore.sharedAssets(entity.id);
      final expenses = _expensesOf(entity);

      String price(String assetId) {
        for (final e in expenses) {
          if (e.assetId == assetId && e.type == ExpenseType.purchase) {
            return 'Price ₹${e.amount.toStringAsFixed(2)}';
          }
        }
        return 'Price not added';
      }

      cards.add(
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.business),
                title: Text('${entity.name} (You)'),
                trailing: Text(share.allowEdit ? 'Can edit' : 'View only'),
              ),
              const Divider(height: 1),
              if (assets.isEmpty) const ListTile(title: Text('No assets yet')),
              for (final asset in assets)
                ListTile(
                  onTap: () => _openAsset(entity, asset),
                  title: Text(asset.name),
                  subtitle: Text(price(asset.id)),
                  trailing: Text(
                    'TCO ₹${AppStore.tco(asset.id).toStringAsFixed(2)}',
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return cards;
  }

  @override
  Widget build(BuildContext context) {
    final name = FamilyStore.familyName;
    final shared = _sharedCards();

    return Scaffold(
      appBar: AppBar(title: Text(name ?? 'Family')),
      body: name == null
          ? Center(
        child: FilledButton(
          onPressed: _createFamily,
          child: const Text('Create family'),
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Members'),
          const Card(
            child: ListTile(
              leading: Icon(Icons.person),
              title: Text('You'),
              subtitle: Text('Admin'),
            ),
          ),
          for (final member in FamilyStore.members)
            Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(member.userId),
                subtitle: const Text('Invite pending'),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(
                        () => FamilyStore.remove(member.userId),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _invite,
            icon: const Icon(Icons.person_add),
            label: const Text('Add member'),
          ),
          const SizedBox(height: 24),
          const Text('Shared with family'),
          if (shared.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Nothing shared yet.'),
            ),
          ...shared,
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _openShare,
            icon: const Icon(Icons.share),
            label: const Text('Share my entities'),
          ),
        ],
      ),
    );
  }
}