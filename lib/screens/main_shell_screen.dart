
import 'package:flutter/material.dart';

import '../widgets/add_recipe_sheet.dart';
import '../widgets/tiabi_bottom_nav.dart';
import '../widgets/tiabi_drawer.dart';
import '../services/api_service.dart';

import 'chefs_screen.dart';
import 'explore_screen.dart';
import 'generate_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class MainShellScreen extends StatefulWidget {
  final int initialIndex;

  const MainShellScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex = widget.initialIndex;

  // Logout function
  void _handleLogout() {
    // Clear the current session
    ApiService.logout();

    // Return to Login and remove all previous screens
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  // Open the Add Recipe bottom sheet
  void _openAddRecipe() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddRecipeSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // Drawer
      drawer: TiabiDrawer(
        onLogoutTap: _handleLogout,
      ),

      // Main screens
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const ExploreScreen(),
          const ChefsScreen(),
          const SizedBox.shrink(),
          const ProfileScreen(),
          GenerateScreen(
            onBack: () => setState(() => _currentIndex = 0),
          ),
        ],
      ),

      // Bottom navigation
      bottomNavigationBar: TiabiBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 2) {
            _openAddRecipe();
          } else {
            setState(() => _currentIndex = index);
          }
        },
        onAddTap: _openAddRecipe,
      ),
    );
  }
}
