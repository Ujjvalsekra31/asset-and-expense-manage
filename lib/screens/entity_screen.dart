import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import '../data/family_store.dart';
import '../models/entity.dart';
import 'family_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class EntityScreen extends StatefulWidget {
  const EntityScreen({super.key});

  @override
  State<EntityScreen> createState() => _EntityScreenState();
}

class _EntityScreenState extends State<EntityScreen> {
  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<String?> _askName(String title, {Entity? entity}) {
    var name = entity?.name ?? '';
    final formKey = GlobalKey<FormState>();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: name,
            autofocus: true,
            maxLength: 30,
            decoration: const InputDecoration(labelText: 'Name'),
            onChanged: (v) => name = v,
            validator: (v) {
              final text = v?.trim() ?? '';
              if (text.isEmpty) return 'Enter a name';
              return AppStore.nameTaken(text, exceptId: entity?.id)
                  ? 'This name already exists'
                  : null;
            },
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
                Navigator.pop(dialogContext, name.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _add() async {
    final name = await _askName('New entity');
    if (name != null && mounted) setState(() => AppStore.addEntity(name));
  }

  Future<void> _rename(Entity entity) async {
    final name = await _askName('Rename entity', entity: entity);
    if (name != null && mounted) setState(() => entity.name = name);
  }

  void _delete(Entity entity) {
    if (AppStore.deleteEntity(entity.id)) {
      setState(() {});
    } else {
      _message('This entity has assets, so it cannot be deleted');
    }
  }

  Future<void> _open(Entity entity) async {
    AppStore.selectedEntityId = entity.id;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
    if (mounted) setState(() {});
  }

  void _openFamily() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FamilyScreen()),
    );
  }

  void _logout() {
    AppStore.clear();
    FamilyStore.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Entities'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final entity in AppStore.entities)
            Card(
              child: ListTile(
                leading: const Icon(Icons.business),
                title: Text(entity.name),
                subtitle: Text('Assets: ${AppStore.assetCount(entity.id)}'),
                onTap: () => _open(entity),
                trailing: PopupMenuButton<String>(
                  onSelected: (v) =>
                  v == 'rename' ? _rename(entity) : _delete(entity),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: const Text('Add entity'),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.group),
              title: const Text('Family'),
              onTap: _openFamily,
            ),
          ),
        ],
      ),
    );
  }
}