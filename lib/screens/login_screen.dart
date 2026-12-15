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
  final _phoneController = TextEditingController();
  final _pinController = TextEditingController();
  bool _obscurePin = true;

  void _handleLogin() {
    final provider = context.read<SaccoProvider>();
    final phone = _phoneController.text.trim();
    final pin = _pinController.text.trim();

    if (phone.isEmpty || pin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.isAmharic ? 'እባክዎ ስልክ ቁጥር እና PIN ያስገቡ' : 'Please enter Phone Number and PIN'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final error = provider.login(phone, pin);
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

  Widget _buildCenterLogo() {
    return Container(
      width: 96,
      height: 96,
      padding: const EdgeInsets.all(4),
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
            errorBuilder: (_, __, ___) => const Icon(Icons.anchor, size: 50, color: Color(0xFFE5B822)),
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton.icon(
                    onPressed: provider.toggleLanguage,
                    icon: const Icon(Icons.language, color: Color(0xFFE5B822), size: 18),
                    label: Text(isAm ? 'English' : 'አማርኛ', style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ),
                ),
                _buildCenterLogo(),
                const SizedBox(height: 14),
                const Text(
                  'መልሕቅ|MELHIK',
                  style: TextStyle(color: Color(0xFFE5B822), fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                const SizedBox(height: 4),
                Text(
                  isAm ? 'መልሕቅ ገንዘብ ቁጠባና ብድር ኃ/የተ/መ/ሥ/ማ' : 'Melhik Saving & Credit Cooperative Ltd.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
                const SizedBox(height: 2),
                const Text(
                  '«Your Tomorrow\'s Rest; Is Today\'s Choice»',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 11, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 22),

                // የአባላት መግቢያ ካርድ
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey.shade800),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAm ? 'የአባላት መግቢያ' : 'Member Login',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          counterText: '',
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(left: 14, right: 8, top: 14),
                            child: Text('+251', style: TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                          hintText: isAm ? 'ስልክ (9 አሃዝ)' : 'Phone (9 digits)',
                          hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                          filled: true,
                          fillColor: const Color(0xFF0D1117),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade800),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE5B822)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pinController,
                        obscureText: _obscurePin,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          counterText: '',
                          prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFE5B822)),
                          hintText: isAm ? 'ባለ 4-አሃዝ ፒን (PIN)' : '4-Digit PIN',
                          hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePin ? Icons.visibility_off : Icons.visibility, color: Colors.white54),
                            onPressed: () => setState(() => _obscurePin = !_obscurePin),
                          ),
                          filled: true,
                          fillColor: const Color(0xFF0D1117),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade800),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE5B822)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F6B4B),
                            foregroundColor: const Color(0xFFE5B822),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _handleLogin,
                          child: Text(isAm ? 'ግባ' : 'Login', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // አዲስ አባልነት ምዝገባ አዝራር
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFE5B822),
                      side: const BorderSide(color: Color(0xFFE5B822), width: 1.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistrationScreen())),
                    icon: const Icon(Icons.person_add_alt_1, size: 19),
                    label: Text(isAm ? 'አዲስ አባልነት ምዝገባ' : 'New Member Registration', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                ),

                const SizedBox(height: 16),

                // የሙከራ መግቢያ (Demo Login Info)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22).withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
border: Border.all(color: Colors.grey.shade800),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
isAm ? 'የሙከራ መግቢያ:' : 'Demo Login:',
style: const TextStyle(color: Color(0xFFE5B822), fontSize: 12, fontWeight: FontWeight.bold),
),
const SizedBox(height: 4),
Text(
isAm ? '• አስተዳዳሪ (Admin): 911000000 | PIN: 0000' : '• Admin: 911000000 | PIN: 0000',
style: const TextStyle(color: Colors.white70, fontSize: 11.5),
),
Text(
isAm ? '• አባል (Member): 911123456 | PIN: 1234' : '• Member: 911123456 | PIN: 1234',
style: const TextStyle(color: Colors.white70, fontSize: 11.5),
),
],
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
