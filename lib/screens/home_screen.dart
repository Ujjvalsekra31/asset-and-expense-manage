import 'package:material_ui/material_ui.dart';
import '../data/app_store.dart';
import 'assets_screen.dart';
import 'dashboard_screen.dart';
import 'expenses_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  static const _titles = ['Dashboard', 'Assets', 'Expenses'];

  void _logout() {
    AppStore.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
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