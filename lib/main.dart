import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/main_dashboard.dart';

void main() {
  runApp(const STTSyncApp());
}

class STTSyncApp extends StatelessWidget {
  const STTSyncApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'STT Sync Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF003366), // Biru Navy
          primary: const Color(0xFF003366),
          secondary: const Color(0xFF00BCD4),
        ),
        useMaterial3: true,
      ),
      initialRoute: '/login', // Pertama kali buka aplikasi langsung ke Login
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) =>
            const MainDashboard(), // Rute ke Dashboard Bendahara
      },
    );
  }
}
