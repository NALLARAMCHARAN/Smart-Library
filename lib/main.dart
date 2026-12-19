import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database/database_helper.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database;
  runApp(const SmartLibraryApp());
}

class SmartLibraryApp extends StatelessWidget {
  const SmartLibraryApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Smart Library',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF12345A), secondary: const Color(0xFF1596A6)),
      scaffoldBackgroundColor: const Color(0xFFF4F7FB),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF12345A), foregroundColor: Colors.white, centerTitle: false),
      cardTheme: CardThemeData(color: Colors.white, elevation: 1, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
      inputDecorationTheme: InputDecorationTheme(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
    ),
    home: const SessionGate(),
  );
}

class SessionGate extends StatefulWidget {
  const SessionGate({super.key});
  @override
  State<SessionGate> createState() => _SessionGateState();
}
class _SessionGateState extends State<SessionGate> {
  String? username;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final u = p.getString('session_user');
    if (mounted) setState(() => username = u);
  }
  @override
  Widget build(BuildContext context) => username == null
      ? LoginScreen(onLogin: (u) => setState(() => username = u))
      : HomeScreen(username: username!, onLogout: () async {
          final p = await SharedPreferences.getInstance();
          await p.remove('session_user');
          if (mounted) setState(() => username = null);
        });
}
