import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/navigation_controller.dart';
import 'ai_recommendations_screen.dart';
import 'crop_search_screen.dart';
import 'farmer_home_screen.dart';
import 'farmer_profile_screen.dart';

class FarmerShell extends StatelessWidget {
  const FarmerShell({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationController>();

    return Scaffold(
      body: IndexedStack(
        index: nav.farmerTab,
        children: const [
          FarmerHomeScreen(),
          CropSearchScreen(),
          AiRecommendationsScreen(),
          FarmerProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: nav.farmerTab,
        onDestinationSelected: nav.setFarmerTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Crops',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'AI Tips',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
