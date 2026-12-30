import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/session_manager.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }

  final loggedIn = await SessionManager.isLoggedIn();
  runApp(AluwinApp(isLoggedIn: loggedIn));
}

class AluwinApp extends StatelessWidget {
  final bool isLoggedIn;
  const AluwinApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aluwin Solution',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF11369E),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF11369E)),
        useMaterial3: true,
      ),
      home: isLoggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
