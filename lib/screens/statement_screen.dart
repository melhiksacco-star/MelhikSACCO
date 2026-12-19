import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/export_service.dart';
import '../services/sacco_provider.dart';
import '../utils/format_utils.dart';
import '../widgets/member_header_banner.dart';

class StatementScreen extends StatelessWidget {
  const StatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final user = provider.currentUser;
    final isAm = provider.isAmharic;

    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF0D1117),
        body: Center(child: Text(isAm ? 'መረጃ አልተገኘም' : 'No user data', style: const TextStyle(color: Colors.white70))),
      );
    }

    final myPayments = provider.paymentRequests
        .where((p) => p.memberId.toUpperCase() == user.id.toUpperCase())
        .toList()
        .reversed
        .toList();

    final myExcelRecords = [
      ...(provider.memberExcelActivities[user.id.toUpperCase()] ?? []),
      ...(provider.memberExcelActivities[user.loanAccountId.toUpperCase()] ?? []),
    ].reversed.toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        foregroundColor: const Color(0xFFE5B822),
        title: Text(isAm ? 'የሂሳብ መግለጫ (Statement)' : 'Member Statement'),
        actions: [
          TextButton.icon(
            onPressed: provider.toggleLanguage,
            icon: const Icon(Icons.language, color: Color(0xFFE5B822), size: 18),
            label: Text(isAm ? 'EN' : 'አማ', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: isAm ? 'Sample እይ እና PDF አውርድ' : 'Preview & Download PDF',
            onPressed: () => ExportService.exportMemberStatementPdf(context, user, provider.paymentRequests),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MemberHeaderBanner(member: user),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF161B22),
                borderRadius: BorderRadius.circular(14),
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
                          isAm ? 'የሂሳብ ማጠቃለያ (Summary)' : 'Account Summary',
                          style: const TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F6B4B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                        onPressed: () => ExportService.exportMemberStatementPdf(context, user, provider.paymentRequests),
                        icon: const Icon(Icons.visibility, size: 15, color: Color(0xFFE5B822)),
                        label: Text(isAm ? 'Sample እይ / PDF አውርድ' : 'Preview & Download PDF', style: const TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white24),
                  _summaryRow(isAm ? 'የቁጠባ መለያ:' : 'Saving ID:', user.id, Colors.white),
                  _summaryRow(isAm ? 'የብድር መለያ:' : 'Loan ID:', user.loanAccountId, Colors.white),
                  _summaryRow(isAm ? 'ጠቅላላ ቁጠባ (Savings):' : 'Total Savings:', '${FormatUtils.money(user.savings)} ETB', const Color(0xFF3FB950)),
                  _summaryRow(isAm ? 'የዕጣ ድርሻ (${user.sharesCount} ዕጣ):' : 'Shares (${user.sharesCount}):', '${FormatUtils.money(user.shareValue)} ETB', Colors.white),
                  _summaryRow(isAm ? 'የትርፍ ክፍፍል (Dividend):' : 'Dividend:', '${FormatUtils.money(user.dividend)} ETB', const Color(0xFFE5B822)),
                  _summaryRow(isAm ? 'የተወሰደ ብድር (Loan Taken):' : 'Loan Taken:', '${FormatUtils.money(user.loanTaken)} ETB', Colors.white70),
                  _summaryRow(isAm ? 'የተከፈለ ብድር (Loan Paid):' : 'Loan Paid:', '${FormatUtils.money(user.loanPaid)} ETB', Colors.white70),
                  _summaryRow(isAm ? 'ቀሪ ብድር (Remaining Loan):' : 'Remaining Loan:', '${FormatUtils.money(user.remainingLoan)} ETB', Colors.orangeAccent),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Text(
              isAm ? 'የአባሉ የግል እንቅስቃሴ (ከExcel መዝገብ የተጫነ)' : 'Personal Activities (Loaded from Excel)',
              style: const TextStyle(color: Color(0xFFE5B822), fontSize: 14, fontWeight: FontWeight.bold),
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
                  isAm ? 'ለመለያ ${user.id} ከExcel የተጫነ ተጨማሪ መግለጫ የለም።' : 'No Excel records found for ${user.id}.',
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
                            child: Text(category, style: const TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 13)),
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

            const SizedBox(height: 16),

            Text(
              isAm ? 'የክፍያ ደረሰኞች ታሪክ' : 'Payment Receipts History',
              style: const TextStyle(color: Color(0xFFE5B822), fontSize: 14, fontWeight: FontWeight.bold),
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
                child: Text(
                  isAm ? 'እስካሁን የተመዘገበ የክፍያ ደረሰኝ የለም።' : 'No payment receipts yet.',
                  style: const TextStyle(color: Colors.white60, fontSize: 12.5),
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
                                p.isApproved ? (isAm ? 'ጸድቋል' : 'Approved') : (isAm ? 'በመጠባበቅ ላይ' : 'Pending'),
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
],
),
const SizedBox(height: 6),
Text(
'${isAm ? "ቀን" : "Date"}: ${p.paymentDate} | ${isAm ? "ደረሰኝ" : "Ref"}: ${p.receiptNo}',
style: const TextStyle(fontSize: 12, color: Colors.white70),
),
const Divider(color: Colors.white24),
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text('${isAm ? "ጠቅላላ" : "Gross"}: ${FormatUtils.money(p.amount)}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
Text('${isAm ? "የባንክ ክፍያ" : "Fee"}: -${FormatUtils.money(p.bankServiceCharge)}', style: const TextStyle(fontSize: 12, color: Colors.redAccent)),
Text(
'${isAm ? "የተጣራ" : "Net"}: ${FormatUtils.money(p.netAmount)} ETB',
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
),
);
}
Widget _summaryRow(String label, String val, Color valColor) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 4),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
Text(val, style: TextStyle(color: valColor, fontWeight: FontWeight.bold, fontSize: 13)),
],
),
);
}
}


