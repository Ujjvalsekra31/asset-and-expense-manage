import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../data/family_store.dart';
import '../models/entity.dart';

class ShareScreen extends StatefulWidget {
  const ShareScreen({super.key});

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  String _status(EntityShare share) {
    if (share.whole) return 'Whole entity shared';
    if (share.assetIds.isEmpty) return 'Not shared';
    return '${share.assetIds.length} asset(s) shared';
  }

  Widget _entityCard(Entity entity) {
    final share = FamilyStore.shareFor(entity.id);
    final assets = FamilyStore.assetsOf(entity.id);

    return Card(
      key: ValueKey(entity.id),
      child: ExpansionTile(
        title: Text(entity.name),
        subtitle: Text(_status(share)),
        children: [
          SwitchListTile(
            title: const Text('Share whole entity'),
            subtitle: const Text('Includes assets you add later'),
            value: share.whole,
            onChanged: (v) => setState(() {
              share.whole = v;
              share.assetIds.clear();
            }),
          ),
          for (final asset in assets)
            CheckboxListTile(
              title: Text(asset.name),
              value: share.whole || share.assetIds.contains(asset.id),
              onChanged: share.whole
                  ? null
                  : (v) => setState(() {
                if (v == true) {
                  share.assetIds.add(asset.id);
                } else {
                  share.assetIds.remove(asset.id);
                }
              }),
            ),
          SwitchListTile(
            title: const Text('Allow edit'),
            subtitle: const Text('Off means family can only view'),
            value: share.allowEdit,
            onChanged: (v) => setState(() => share.allowEdit = v),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Share with family')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final entity in AppStore.entities) _entityCard(entity),
        ],
      ),
    );
  }
}
