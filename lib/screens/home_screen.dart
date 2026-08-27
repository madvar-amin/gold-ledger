import 'package:flutter/material.dart';

import 'business/customers_screen.dart';
import 'personal/personal_dashboard.dart';

/// صفحه اصلی برنامه: سوییچ بین «حساب‌داری شخصی» و «حساب‌داری کاری (طلا)».
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _screens = [
    PersonalDashboard(),
    CustomersScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings), label: 'شخصی'),
          NavigationDestination(icon: Icon(Icons.diamond_outlined), selectedIcon: Icon(Icons.diamond), label: 'کاری (طلا)'),
        ],
      ),
    );
  }
}
