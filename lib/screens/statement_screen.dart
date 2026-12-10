import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/export_service.dart';
import '../services/sacco_provider.dart';

class StatementScreen extends StatelessWidget {
  const StatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final user = provider.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('መረጃ አልተገኘም')));

    final myPayments = provider.paymentRequests.where((p) => p.memberId == user.id).toList().reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('የሂሳብ መግለጫ (Statement)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'PDF አውርድ',
            onPressed: () => ExportService.exportMemberStatementPdf(user, provider.paymentRequests),
          ),
        ],
      ),
      body: myPayments.isEmpty
          ? const Center(child: Text('እስካሁን የተመዘገበ የክፍያ ታሪክ የለም'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: myPayments.length,
              itemBuilder: (_, i) {
                final p = myPayments[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(p.type, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: p.isApproved ? Colors.green.shade100 : Colors.orange.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                p.isApproved ? 'ጸድቋል (Approved)' : 'በመጠባበቅ ላይ (Pending)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: p.isApproved ? Colors.green.shade800 : Colors.orange.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('የተከፈለበት ቀን: ${p.paymentDate} | ደረሰኝ ቁጥር: ${p.receiptNo}', style: const TextStyle(fontSize: 12, color: Colors.black87)),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('ጠቅላላ: ${p.amount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12)),
                            Text('የባንክ ክፍያ: -${p.bankServiceCharge.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Colors.red)),
                            Text('የተጣራ: ${p.netAmount.toStringAsFixed(2)} ብር', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.teal)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
