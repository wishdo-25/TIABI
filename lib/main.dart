import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'theme/tiabi_theme.dart';

void main() {
  runApp(const TiabiApp());
}

class TiabiApp extends StatelessWidget {
  const TiabiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tiabi',
      debugShowCheckedModeBanner: false,
      theme: buildTiabiTheme(),
      home: const LoginScreen(),
    );
  }
}
