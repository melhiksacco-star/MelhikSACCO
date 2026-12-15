import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/sacco_provider.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  Widget _buildTopLogo() {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE5B822), width: 1.5),
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/logo.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.anchor, size: 22, color: Color(0xFFE5B822)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final isAm = provider.isAmharic;

    final List<Map<String, dynamic>> slides = [
      {
        'icon': Icons.savings_rounded,
        'title': isAm ? 'የነገ ዕረፍትዎ፤ የዛሬ ምርጫዎ ነው!' : 'Your Tomorrow\'s Rest; Is Today\'s Choice!',
        'desc': isAm
            ? 'በትንሽ ጅማሮ ትልቅ ህልምዎን ያሳኩ፤ አስተማማኝ እና አትራፊ የቁጠባ ባህል ከመልሕቅ ጋር ይጀምሩ፡፡'
            : 'Achieve your big dreams with a small start; begin a reliable and profitable saving culture with Melhik.',
      },
      {
        'icon': Icons.verified_user_rounded,
        'title': isAm ? 'በፋይዳ መታወቂያ የተደገፈ ምዝገባ' : 'Fayda Digital ID Registration',
        'desc': isAm
            ? 'የአባልነት እና የወራሽ መረጃዎን ከብሔራዊ ፋይዳ መታወቂያዎ ላይ በቀላሉ እና በትክክል ይመዝገቡ፡፡'
            : 'Register your member and beneficiary details accurately using your National Fayda ID.',
      },
      {
        'icon': Icons.account_balance_wallet_rounded,
        'title': isAm ? 'ግልጽ የሂሳብ እንቅስቃሴ' : 'Transparent Financial Tracking',
        'desc': isAm
            ? 'ቁጠባዎን፣ ዕጣዎን፣ ብድርዎን እና የትርፍ ክፍፍልዎን በማንኛውም ጊዜ በቀጥታ ይከታተሉ፡፡'
            : 'Track your savings, shares, loans, and dividends anytime with full transparency.',
      },
    ];

    void goToLogin() {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            children: [
              // ከላይ በግራ ሎጎ + መልሕቅ|MELHIK፣ ከላይ በቀኝ ቋንቋ መቀየሪያ
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _buildTopLogo(),
                      const SizedBox(width: 10),
                      const Text(
                        'መልሕቅ|MELHIK',
                        style: TextStyle(color: Color(0xFFE5B822), fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B22),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFE5B822).withValues(alpha: 0.55)),
                    ),
                    child: InkWell(
                      onTap: provider.toggleLanguage,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.language, color: Color(0xFFE5B822), size: 17),
                          const SizedBox(width: 6),
                          Text(
                            isAm ? 'English' : 'አማርኛ',
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // መሃል: ስላይዶች
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (idx) => setState(() => _currentIndex = idx),
                  itemBuilder: (_, i) {
                    final item = slides[i];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F6B4B).withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE5B822), width: 1.5),
                          ),
                          child: Icon(item['icon'] as IconData, size: 58, color: const Color(0xFFE5B822)),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          item['title'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFFE5B822), fontSize: 19, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item['desc'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.55),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // ነጥቦች (Indicators)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  slides.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 7,
                    width: _currentIndex == i ? 22 : 7,
                    decoration: BoxDecoration(
                      color: _currentIndex == i ? const Color(0xFFE5B822) : Colors.grey.shade700,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ከታች: "ቀጣይ" / "Next" በአንድ ቋንቋ ብቻ
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6B4B),
                    foregroundColor: const Color(0xFFE5B822),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    if (_currentIndex < slides.length - 1) {
                      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                    } else {
                      goToLogin();
                    }
                  },
                  child: Text(
                    _currentIndex == slides.length - 1
                        ? (isAm ? 'ጀምር' : 'Get Started')
                        : (isAm ? 'ቀጣይ' : 'Next'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // ከስሩ: "ዝለል" / "Skip" በአንድ ቋንቋ ብቻ
              TextButton(
                onPressed: goToLogin,
                child: Text(
                  isAm ? 'ዝለል' : 'Skip',
                  style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
