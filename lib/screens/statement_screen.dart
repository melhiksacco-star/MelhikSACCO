import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/export_service.dart';
import '../services/sacco_provider.dart';
import '../widgets/member_header_banner.dart';

class StatementScreen extends StatelessWidget {
  const StatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final user = provider.currentUser;
    if (user == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D1117),
        body: Center(child: Text('መረጃ አልተገኘም', style: TextStyle(color: Colors.white70))),
      );
    }

    // የአባሉ የራሱ ብቻ በመለያው (ID) መሠረት የተለዩ መረጃዎች
    final myPayments = provider.paymentRequests
        .where((p) => p.memberId.toUpperCase() == user.id.toUpperCase())
        .toList()
        .reversed
        .toList();

    final myExcelRecords = (provider.memberExcelActivities[user.id.toUpperCase()] ?? [])
        .reversed
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        foregroundColor: const Color(0xFFE5B822),
        title: const Text('የአባሉ የግል እንቅስቃሴ (Statement)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'PDF አውርድ',
            onPressed: () => ExportService.exportMemberStatementPdf(user, provider.paymentRequests),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // በሁሉም ገጽ ላይ የሚታይ የአባል ፎቶ፣ ስም፣ መለያ፣ ጾታ እና ዕድሜ
          MemberHeaderBanner(member: user),
          const SizedBox(height: 16),

          // 1. ከAdmin በExcel / XLSM የተጫኑ የአባሉ የግል እንቅስቃሴዎች
          const Text(
            'ከማኅበሩ Excel መዝገብ የተጫኑ የግል እንቅስቃሴዎች',
            style: TextStyle(color: Color(0xFFE5B822), fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (myExcelRecords.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF161B22),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade800),
              ),
              child: Text(
                'ለመለያ ቁጥር ${user.id} በExcel የተጫነ ተጨማሪ እንቅስቃሴ የለም።',
                style: const TextStyle(color: Colors.white60, fontSize: 12.5),
              ),
            )
          else
            ...myExcelRecords.map((row) {
              final category = row['category'] ?? 'Excel መዝገብ';
              final date = row['date'] ?? '';
              final details = row.entries
                  .where((e) => e.key != 'category' && e.key != 'date')
                  .map((e) => '${e.key}: ${e.value}')
                  .join('  |  ');

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF161B22),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF0F6B4B)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            category,
                            style: const TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                        Text(date, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                      ],
                    ),
                    const Divider(color: Colors.white24),
                    Text(details, style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.4)),
                  ],
                ),
              );
            }),

          const SizedBox(height: 18),

          // 2. በደረሰኝ የተላኩ የአባሉ ክፍያዎች
          const Text(
            'በክፍያ ደረሰኝ የተመዘገቡ እንቅስቃሴዎች',
            style: TextStyle(color: Color(0xFFE5B822), fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (myPayments.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF161B22),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade800),
              ),
              child: const Text(
                'እስካሁን የተመዘገበ የክፍያ ደረሰኝ የለም።',
                style: TextStyle(color: Colors.white60, fontSize: 12.5),
              ),
            )
          else
            ...myPayments.map((p) {
              return Card(
                color: const Color(0xFF161B22),
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(p.type, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Colors.white)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: p.isApproved ? const Color(0xFF0F6B4B) : Colors.orange.shade900,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              p.isApproved ? 'ጸድቋል' : 'በመጠባበቅ ላይ',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'ቀን: ${p.paymentDate} | ደረሰኝ ቁጥር: ${p.receiptNo}',
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                      const Divider(color: Colors.white24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('ጠቅላላ: ${p.amount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
                          Text('የባንክ ክፍያ: -${p.bankServiceCharge.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Colors.redAccent)),
                          Text(
                            'የተጣራ: ${p.netAmount.toStringAsFixed(2)} ብር',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFE5B822)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
