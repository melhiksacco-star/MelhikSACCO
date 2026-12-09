import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);

    final List<Map<String, dynamic>> slides = [
      {
        'icon': Icons.savings_rounded,
        'title': provider.isAmharic ? 'አስተማማኝ እና ትርፋማ ቁጠባ' : 'Safe & Profitable Savings',
        'desc': provider.isAmharic
            ? 'በመልሕቅ ገንዘብ ቁጠባና ብድር ኅብረት ሥራ ማኅበር ዛሬ ይቆጥቡ፣ የነገ እረፍትዎን ያረጋግጡ።'
            : "Save today with Melhik SACCO and secure your tomorrow's financial peace.",
      },
      {
        'icon': Icons.pie_chart_rounded,
        'title': provider.isAmharic ? 'የባለቤትነት ዕጣ (Shares)' : 'Cooperative Share Ownership',
        'desc': provider.isAmharic
            ? '1 ሼር በ 1,000 ብር በመግዛት የማኅበሩ ባለቤት እና የዓመታዊ ትርፍ ክፍፍል ተጠቃሚ ይሁኑ።'
            : 'Buy shares at 1,000 ETB each to become a co-owner and earn annual dividends.',
      },
      {
        'icon': Icons.account_balance_rounded,
        'title': provider.isAmharic ? 'ፈጣን እና ፍትሐዊ ብድር' : 'Fast & Fair Loan Access',
        'desc': provider.isAmharic
            ? 'በቆጠቡት ገንዘብ እስከ 3 እጥፍ የሚደርስ ብድር በዝቅተኛ ወለድ እና በቀላል አሰራር ያግኙ።'
            : 'Access loans up to 3x your savings balance with transparent terms and low interest.',
      },
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/logo.png',
                          width: 34,
                          height: 34,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.anchor_rounded,
                            color: AppTheme.gold,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        strings.appBrand,
                        style: const TextStyle(
                          color: AppTheme.gold,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: provider.toggleLanguage,
                    icon: const Icon(Icons.language, color: AppTheme.gold, size: 18),
                    label: Text(
                      strings.langToggleLabel,
                      style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final item = slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            color: AppTheme.cardNavy,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.gold.withOpacity(0.5), width: 2),
                          ),
                          child: Icon(
                            item['icon'] as IconData,
                            size: 64,
                            color: AppTheme.gold,
                          ),
                        ),
                        const SizedBox(height: 36),
                        Text(
                          item['title'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textWhite,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          item['desc'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppTheme.textMuted,
                            height: 1.5,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  slides.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentPage == index ? 26 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? AppTheme.gold : AppTheme.cardNavyLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _goToLogin,
                    child: Text(
                      strings.skip,
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 15),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_currentPage < slides.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _goToLogin();
                      }
                    },
                    child: Text(
                      _currentPage == slides.length - 1 ? strings.getStarted : strings.next,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
