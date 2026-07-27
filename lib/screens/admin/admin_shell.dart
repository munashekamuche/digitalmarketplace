import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/navigation_controller.dart';
import 'admin_dashboard_screen.dart';
import 'crop_list_screen.dart';
import 'supplier_management_screen.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationController>();

    return Scaffold(
      body: IndexedStack(
        index: nav.adminTab,
        children: const [
          AdminDashboardScreen(),
          CropListScreen(),
          SupplierManagementScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: nav.adminTab,
        onDestinationSelected: nav.setAdminTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.grass_outlined),
            selectedIcon: Icon(Icons.grass),
            label: 'Crops',
          ),
          NavigationDestination(
            icon: Icon(Icons.store_outlined),
            selectedIcon: Icon(Icons.store),
            label: 'Suppliers',
          ),
        ],
      ),
    );
  }
}
