import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_nav_screen.dart';
import 'services/sacco_provider.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFF0D1117),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'ስህተት ተፈጥሯል:\n${details.exception}',
            style: const TextStyle(color: Color(0xFFE5B822), fontSize: 13),
          ),
        ),
      ),
    );
  };
  runApp(
    ChangeNotifierProvider(
      create: (_) => SaccoProvider(),
      child: const MelhikSaccoApp(),
    ),
  );
}

class MelhikSaccoApp extends StatelessWidget {
  const MelhikSaccoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SaccoProvider>(context);
    return MaterialApp(
      title: 'መልሕቅ | MELHIK SACCO',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      home: provider.currentUser != null ? const MainNavScreen() : const LoginScreen(),
    );
  }
}
