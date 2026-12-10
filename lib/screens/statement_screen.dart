import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../services/export_service.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';

class StatementScreen extends StatelessWidget {
  const StatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAm = provider.isAmharic;
    final user = provider.currentUser!;
    final fmt = NumberFormat('#,##0.00', 'en_US');

    final myPayments = provider.paymentRequests.where((p) => p.memberId == user.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navStatement),
        actions: [
          IconButton(
            tooltip: isAm ? 'PDF አውርድ' : 'Download PDF',
            icon: const Icon(Icons.picture_as_pdf_rounded, color: AppTheme.gold),
            onPressed: () {
              ExportService.generateMemberStatementPdf(
                member: user,
                payments: provider.paymentRequests,
                loans: provider.loanRequests,
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _SummaryRow(isAm ? 'መደበኛ ቁጠባ' : 'Regular Savings', '${fmt.format(user.savings)} ETB'),
                  _SummaryRow(isAm ? 'የሼር ዋጋ (${user.sharesCount})' : 'Shares Value (${user.sharesCount})', '${fmt.format(user.shareValue)} ETB'),
                  _SummaryRow(isAm ? 'የተወሰደ ብድር' : 'Total Loan Taken', '${fmt.format(user.loanTaken)} ETB'),
                  _SummaryRow(isAm ? 'የተመለሰ ብድር' : 'Total Loan Paid', '${fmt.format(user.loanPaid)} ETB'),
                  _SummaryRow(isAm ? 'ቀሪ ብድር' : 'Remaining Loan', '${fmt.format(user.remainingLoan)} ETB', isHighlight: true),
                  _SummaryRow(isAm ? 'የትርፍ ክፍፍል (Dividend)' : 'Accrued Dividend', '${fmt.format(user.dividend)} ETB'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              ExportService.generateMemberStatementPdf(
                member: user,
                payments: provider.paymentRequests,
                loans: provider.loanRequests,
              );
            },
            icon: const Icon(Icons.download_rounded),
            label: Text(isAm ? 'የሂሳብ መግለጫ በ PDF አውርድ' : 'Download Statement (PDF)'),
          ),
          const SizedBox(height: 20),
          Text(
            isAm ? 'የክፍያ እና ቁጠባ ታሪክ' : 'Transaction History',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (myPayments.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  isAm ? 'እስካሁን የተመዘገበ ክፍያ የለም' : 'No transactions recorded yet',
                  style: const TextStyle(color: AppTheme.textMuted),
                ),
              ),
            )
          else
            ...myPayments.map(
              (p) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(
                    p.isApproved ? Icons.check_circle : Icons.hourglass_top_rounded,
                    color: p.isApproved ? AppTheme.success : AppTheme.gold,
                  ),
                  title: Text('${p.type.toUpperCase()} - ${fmt.format(p.amount)} ETB'),
                  subtitle: Text('${p.date} | Ref: ${p.receiptNo}'),
                  trailing: Text(
                    p.isApproved ? (isAm ? 'ጸድቋል' : 'Approved') : (isAm ? 'በመጠባበቅ ላይ' : 'Pending'),
                    style: TextStyle(
                      color: p.isApproved ? AppTheme.success : AppTheme.gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const _SummaryRow(this.label, this.value, {this.isHighlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isHighlight ? AppTheme.danger : AppTheme.textWhite,
            ),
          ),
        ],
      ),
    );
  }
}
