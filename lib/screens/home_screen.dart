import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import 'assets_screen.dart';
import 'dashboard_screen.dart';
import 'expenses_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  static const _titles = ['Dashboard', 'Assets', 'Expenses'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${AppStore.selectedEntity.name} • ${_titles[_index]}'),
      ),
      body: switch (_index) {
        1 => const AssetsScreen(),
        2 => const ExpensesScreen(),
        _ => const DashboardScreen(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.devices), label: 'Assets'),
          NavigationDestination(icon: Icon(Icons.receipt), label: 'Expenses'),
        ],
      ),
    );
  }
}