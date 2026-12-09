import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/member_header_banner.dart';

class AboutSaccoScreen extends StatelessWidget {
  const AboutSaccoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAm = provider.isAmharic;

    return Scaffold(
      appBar: AppBar(title: Text(strings.navAbout)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const MemberHeaderBanner(),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.cardNavy,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.gold.withOpacity(0.4)),
            ),
            child: Column(
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/logo.png',
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.anchor_rounded,
                      size: 48,
                      color: AppTheme.gold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  strings.fullSaccoName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.gold),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.motto,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontStyle: FontStyle.italic, color: AppTheme.textMuted, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _InfoBlock(
            title: isAm ? 'ራዕይ (Vision)' : 'Vision',
            lines: [
              isAm
                  ? 'በኢትዮጵያ ውስጥ ታማኝ፣ ዘመናዊ እና በአባላቱ ሕይወት ላይ ተጨባጭ ለውጥ የሚያመጣ ቀዳሚ የገንዘብ ቁጠባና ብድር ኅብረት ሥራ ማኅበር መሆን።'
                  : 'To become a premier, trusted, and technology-driven saving and credit cooperative transforming members livelihoods in Ethiopia.',
            ],
          ),
          _InfoBlock(
            title: isAm ? 'ተልዕኮ (Mission)' : 'Mission',
            lines: [
              isAm
                  ? 'የአባላትን የቁጠባ ባህል በማሳደግ፣ ፍትሐዊና ፈጣን የብድር አገልግሎት በመስጠት የአባላትን ኢኮኖሚያዊ ተጠቃሚነት ማረጋገጥ።'
                  : 'To foster a strong saving culture and provide fair, accessible credit services to uplift members livelihoods.',
            ],
          ),
          _InfoBlock(
            title: isAm ? 'ዋና ዋና የቁጠባ እና ብድር መርሆዎች' : 'Core Savings & Loan Terms',
            lines: isAm
                ? [
                    '• መደበኛ ቁጠባ ዓመታዊ ወለድ = 5%',
                    '• የብድር አቅም = እስከቆጠቡት ገንዘብ 3 እጥፍ (3x)',
                    '• ዓመታዊ የብድር ወለድ = 12% (በቀሪ ሒሳብ ላይ የሚታሰብ)',
                    '• 1 የባለቤትነት ሼር ዋጋ = 1,000 ብር',
                  ]
                : [
                    '• Regular Savings Interest = 5% p.a.',
                    '• Maximum Loan Capacity = 3x Regular Savings',
                    '• Standard Loan Interest = 12% p.a. (Declining Balance)',
                    '• 1 Share Price = 1,000 ETB',
                  ],
          ),
          const SizedBox(height: 10),
          Text(
            isAm ? 'የማኅበሩ መተዳደሪያ ደንብ እና 5ቱ መመሪያዎች' : 'Cooperative Bylaw & 5 Policies',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...provider.policyDocs.map(
            (doc) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.description_rounded, color: AppTheme.gold),
                title: Text(isAm ? doc.titleAm : doc.titleEn),
                subtitle: Text(
                  doc.fileName ?? (isAm ? 'በማኅበሩ ጽ/ቤት የጸደቀ ሰነድ' : 'Official Approved Document'),
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
                trailing: const Icon(Icons.verified, color: AppTheme.success, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final String title;
  final List<String> lines;

  const _InfoBlock({required this.title, required this.lines});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            ...lines.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(line, style: const TextStyle(color: AppTheme.textWhite, height: 1.4, fontSize: 13)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
