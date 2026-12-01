import 'package:flutter/material.dart';
import '../theme/tiabi_theme.dart';

class TiabiDrawer extends StatelessWidget {
  final VoidCallback? onLanguageTap;
  final VoidCallback? onLogoutTap;

  const TiabiDrawer({
    super.key,
    this.onLanguageTap,
    this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: TiabiColors.darkSlate,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(18)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 28),
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.eco_outlined, color: Colors.white, size: 30),
                    SizedBox(height: 2),
                    Text(
                      'TIABI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  onLanguageTap?.call();
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Icon(Icons.language, color: Colors.white70, size: 20),
                      SizedBox(width: 14),
                      Text(
                        'Language',
                        style: TextStyle(color: Colors.white, fontSize: 14.5),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(color: Colors.white24, height: 18, thickness: 1),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  onLogoutTap?.call();
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.white70, size: 20),
                      SizedBox(width: 14),
                      Text(
                        'Log out',
                        style: TextStyle(color: Colors.white, fontSize: 14.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}
