import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';
import 'about_sacco_screen.dart';
import 'admin_screen.dart';
import 'home_screen.dart';
import 'loans_screen.dart';
import 'profile_screen.dart';
import 'statement_screen.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAdmin = provider.currentUser?.isAdmin ?? false;

    final screens = <Widget>[
      const HomeScreen(),
      const StatementScreen(),
      const LoansScreen(),
      const AboutSaccoScreen(),
      const ProfileScreen(),
      if (isAdmin) const AdminScreen(),
    ];

    final items = <BottomNavigationBarItem>[
      BottomNavigationBarItem(icon: const Icon(Icons.home_rounded), label: strings.navHome),
      BottomNavigationBarItem(icon: const Icon(Icons.receipt_long_rounded), label: strings.navStatement),
      BottomNavigationBarItem(icon: const Icon(Icons.account_balance_wallet_rounded), label: strings.navLoans),
      BottomNavigationBarItem(icon: const Icon(Icons.info_outline_rounded), label: strings.navAbout),
      BottomNavigationBarItem(icon: const Icon(Icons.person_rounded), label: strings.navProfile),
      if (isAdmin)
        BottomNavigationBarItem(icon: const Icon(Icons.admin_panel_settings_rounded), label: strings.navAdmin),
    ];

    if (_selectedIndex >= screens.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (idx) => setState(() => _selectedIndex = idx),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.cardNavy,
        selectedItemColor: AppTheme.gold,
        unselectedItemColor: AppTheme.textMuted,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        items: items,
      ),
    );
  }
}
