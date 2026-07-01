import 'package:flutter/material.dart';

import 'dashboard_screen.dart';
import 'readiness_screen.dart';
import 'training_log_screen.dart';
import 'progress_screen.dart';
import 'premium_screen.dart';
import 'settings_screen.dart';
import 'admin_dashboard_screen.dart';
import '../state/app_state.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  List<Widget> get _pages {
    final pages = [
      const DashboardScreen(), // Home
      const ReadinessScreen(),
      const TrainingLogScreen(),
      const ProgressScreen(),
      const PremiumScreen(),
      const SettingsScreen(), // Profile
    ];

    if (AppState.instance.isAdmin) {
      pages.add(const AdminDashboardScreen());
    }

    return pages;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.limeAccent,
        unselectedItemColor: Colors.white60,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          const BottomNavigationBarItem(
            icon: Icon(Icons.check_circle_outline),
            label: "Readiness",
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: "Training",
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: "Progress",
          ),
          const BottomNavigationBarItem(icon: Icon(Icons.star), label: "Premium"),
          const BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          if (AppState.instance.isAdmin)
            const BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: "Admin"),
        ],
      ),
    );
  }
}
