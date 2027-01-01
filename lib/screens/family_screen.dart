import 'package:material_ui/material_ui.dart';
import '../data/family_store.dart';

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

  @override
  Widget build(BuildContext context) {
    final name = FamilyStore.familyName;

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
        ],
      ),
    );
  }
}
