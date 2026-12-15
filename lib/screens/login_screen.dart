import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/sacco_provider.dart';
import 'main_nav_screen.dart';
import 'registration_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idController = TextEditingController();
  final _pinController = TextEditingController();
  bool _obscurePin = true;

  void _handleLogin() {
    final provider = context.read<SaccoProvider>();
    final id = _idController.text.trim();
    final pin = _pinController.text.trim();

    if (id.isEmpty || pin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.isAmharic ? 'እባክዎ መለያ ቁጥር እና PIN ያስገቡ' : 'Please enter Member ID and PIN'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final error = provider.login(id, pin);
    if (error == null) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavScreen()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
      );
    }
  }

  Widget _buildLogo() {
    return Container(
      width: 96,
      height: 96,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF161B22),
        border: Border.all(color: const Color(0xFFE5B822), width: 2),
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/logo.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.account_balance, size: 48, color: Color(0xFFE5B822)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final isAm = provider.isAmharic;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton.icon(
                    onPressed: provider.toggleLanguage,
                    icon: const Icon(Icons.language, color: Color(0xFFE5B822), size: 18),
                    label: Text(isAm ? 'English' : 'አማርኛ', style: const TextStyle(color: Color(0xFFE5B822))),
                  ),
                ),
                _buildLogo(),
                const SizedBox(height: 14),
                Text(
                  isAm ? 'መልህቅ ገንዘብ ቁጠባና ብድር ኃ/የተ/መ/ሥ/ማ' : 'Melhik Saving & Credit Cooperative',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFE5B822), fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade800),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _idController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: isAm ? 'የአባል መለያ (ID) ወይም ስልክ ቁጥር' : 'Member ID or Phone Number',
                          labelStyle: const TextStyle(color: Colors.white70, fontSize: 13),
                          prefixIcon: const Icon(Icons.person, color: Color(0xFFE5B822)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _pinController,
                        obscureText: _obscurePin,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: isAm ? 'የይለፍ ቃል (4 አሃዝ PIN)' : '4-Digit PIN',
                          labelStyle: const TextStyle(color: Colors.white70, fontSize: 13),
                          prefixIcon: const Icon(Icons.lock, color: Color(0xFFE5B822)),
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePin ? Icons.visibility_off : Icons.visibility, color: Colors.white54),
                            onPressed: () => setState(() => _obscurePin = !_obscurePin),
                          ),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F6B4B),
                            foregroundColor: const Color(0xFFE5B822),
                            side: const BorderSide(color: Color(0xFFE5B822), width: 1.2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _handleLogin,
                          child: Text(isAm ? 'ግባ (Login)' : 'Login', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistrationScreen())),
                  child: Text(
                    isAm ? 'አዲስ አባል ነዎት? እዚህ ይመዝገቡ (Sign Up)' : 'New Member? Register Here (Sign Up)',
                    style: const TextStyle(color: Color(0xFFE5B822), fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
