import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sacco_models.dart';
import '../services/export_service.dart';
import '../services/sacco_provider.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  void _showImageDialog(BuildContext context, String title, String? path) {
    if (path == null || path.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ምስል አልተገኘም')));
      return;
    }
    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        content: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(path), fit: BoxFit.contain)),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('ዝጋ'))],
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context, SaccoProvider provider) {
    final reasonCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('አዲስ ወጪ መመዝገቢያ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'የወጪው ምክንያት')),
            const SizedBox(height: 8),
            TextField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'የገንዘብ መጠን (ብር)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('ሰርዝ')),
          ElevatedButton(
            onPressed: () {
              final amt = double.tryParse(amountCtrl.text) ?? 0.0;
              if (reasonCtrl.text.isNotEmpty && amt > 0) {
                provider.addExpense(ExpenseModel(
                  id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
                  reason: reasonCtrl.text.trim(),
                  amount: amt,
                  spentBy: provider.currentUser?.fullNameAm ?? 'Admin',
                  date: DateTime.now().toString().split(' ')[0],
                ));
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('መዝግብ'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndSaveFile(BuildContext context, SaccoProvider provider, String key, bool isExcel) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: isExcel ? ['xlsm', 'xlsx', 'xls', 'csv'] : ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      final name = result.files.single.name;
      if (isExcel) {
        await provider.updateExcelDoc(key, path, name);
      } else {
        await provider.updatePolicy(key, path, name);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ፋይሉ ተጭኗል: $name')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final pendingMembers = provider.members.where((m) => !m.isApproved).toList();
    final pendingPayments = provider.paymentRequests.where((p) => !p.isApproved).toList();
    final pendingLoans = provider.loanRequests.where((l) => !l.isApproved).toList();

    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('የአስተዳዳሪ መቆጣጠሪያ (Admin)'),
          actions: [
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'የአባላት ሪፖርት (CSV/Excel)',
              onPressed: () async {
                final file = await ExportService.exportMembersToCsv(provider.members);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ሪፖርት ተቀምጧል: ${file.path}')));
                }
              },
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'አባላት (${pendingMembers.length})'),
              Tab(text: 'ክፍያዎች (${pendingPayments.length})'),
              Tab(text: 'ብድር (${pendingLoans.length})'),
              const Tab(text: 'ወጪዎች'),
              const Tab(text: 'XLSM / Excel መጫኛ'),
              const Tab(text: 'ደንቦች (PDF)'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // 1. አባላት ማጽደቂያ
            pendingMembers.isEmpty
                ? const Center(child: Text('ማጽደቅ የሚጠብቅ አዲስ አባል የለም'))
                : ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: pendingMembers.length,
                    itemBuilder: (BuildContext ctx, int i) {
                      final m = pendingMembers[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => _showImageDialog(context, m.fullNameAm, m.photoPath),
                                    child: CircleAvatar(
                                      radius: 26,
                                      backgroundImage: m.photoPath != null ? FileImage(File(m.photoPath!)) : null,
                                      child: m.photoPath == null ? const Icon(Icons.person) : null,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${m.fullNameAm} (${m.id})', style: const TextStyle(fontWeight: FontWeight.bold)),
                                        Text(m.fullNameEn, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                        Text('FAN: ${m.faydaFan} | ስልክ: ${m.phone}', style: const TextStyle(fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(),
                              Text('አድራሻ: ${m.fullAddressAm} | ጾታ: ${m.genderAm} | እድሜ: ${m.age}', style: const TextStyle(fontSize: 12)),
                              Text('የሥራ ዘርፍ: ${m.occupation}', style: const TextStyle(fontSize: 12)),
                              Text('ወራሽ: ${m.benFullNameAm} (${m.benRelationship}) - ${m.benPhone}', style: const TextStyle(fontSize: 12, color: Colors.teal)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(onPressed: () => _showImageDialog(context, 'የወራሽ ፎቶ', m.benPhotoPath), icon: const Icon(Icons.image, size: 16), label: const Text('የወራሽ ፎቶ')),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                                    onPressed: () => provider.approveMember(m.id),
                                    icon: const Icon(Icons.check, size: 16),
                                    label: const Text('አባልነቱን አጽድቅ'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // 2. ክፍያዎች ማጽደቂያ
            pendingPayments.isEmpty
                ? const Center(child: Text('ማጽደቅ የሚጠብቅ ክፍያ የለም'))
                : ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: pendingPayments.length,
                    itemBuilder: (BuildContext ctx, int i) {
                      final p = pendingPayments[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${p.memberName} (${p.memberId})', style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('አይነት: ${p.type} | ቀን: ${p.paymentDate}', style: const TextStyle(fontSize: 12)),
                              Text('ደረሰኝ ቁጥር: ${p.receiptNo}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text('ጠቅላላ: ${p.amount.toStringAsFixed(2)} | የባንክ ክፍያ: -${p.bankServiceCharge.toStringAsFixed(2)} | የተጣራ: ${p.netAmount.toStringAsFixed(2)} ብር', style: const TextStyle(fontSize: 12, color: Colors.teal, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
Row(
mainAxisAlignment: MainAxisAlignment.end,
children: [
TextButton.icon(onPressed: () => _showImageDialog(context, 'ደረሰኝ (${p.receiptNo})', p.receiptImagePath), icon: const Icon(Icons.receipt, size: 16), label: const Text('ደረሰኝ እይ')),
const SizedBox(width: 8),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
onPressed: () => provider.approvePayment(p.id),
icon: const Icon(Icons.check, size: 16),
label: const Text('ክፍያውን አጽድቅ'),
),
],
),
],
),
),
);
},
),
// 3. ብድር ማጽደቂያ
pendingLoans.isEmpty
? const Center(child: Text('ማጽደቅ የሚጠብቅ ብድር የለም'))
: ListView.builder(
padding: const EdgeInsets.all(10),
itemCount: pendingLoans.length,
itemBuilder: (BuildContext ctx, int i) {
final l = pendingLoans[i];
return Card(
child: ListTile(
title: Text('${l.memberName} - ${l.amount.toStringAsFixed(2)} ብር'),
subtitle: Text('ወራት: ${l.months} | ዋስ: ${l.guarantorId} | ተመላሽ: ${l.totalReturn.toStringAsFixed(2)}'),
trailing: ElevatedButton(onPressed: () => provider.approveLoan(l.id), child: const Text('አጽድቅ')),
),
);
},
),
// 4. ወጪዎች መዝገብ
Scaffold(
floatingActionButton: FloatingActionButton(
onPressed: () => _showAddExpenseDialog(context, provider),
child: const Icon(Icons.add),
),
body: provider.expenses.isEmpty
? const Center(child: Text('የተመዘገበ ወጪ የለም'))
: ListView.builder(
padding: const EdgeInsets.all(10),
itemCount: provider.expenses.length,
itemBuilder: (BuildContext ctx, int i) {
final e = provider.expenses[i];
return Card(
child: ListTile(
title: Text(e.reason),
subtitle: Text('ቀን: ${e.date} | በ: ${e.spentBy}'),
trailing: Text('${e.amount.toStringAsFixed(2)} ብር', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
),
);
},
),
),
// 5. XLSM / Excel ፋይሎች መጫኛ (የተመዘገቡ አባላት፣ ቁጠባ፣ ብድር እና ሌሎች መረጃዎች)
ListView.builder(
padding: const EdgeInsets.all(12),
itemCount: provider.excelDocs.length,
itemBuilder: (BuildContext ctx, int i) {
final doc = provider.excelDocs[i];
final hasFile = doc.fileName != null && doc.fileName!.isNotEmpty;
return Card(
margin: const EdgeInsets.only(bottom: 10),
child: ListTile(
leading: const Icon(Icons.table_chart, color: Colors.green, size: 32),
title: Text(doc.titleAm, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
subtitle: Text(
hasFile ? 'የተጫነ ፋይል: ${doc.fileName}' : 'ምንም .xlsm / .xlsx ፋይል አልተጫነም',
style: TextStyle(fontSize: 12, color: hasFile ? Colors.teal : Colors.grey),
),
trailing: ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white),
onPressed: () => _pickAndSaveFile(context, provider, doc.key, true),
icon: const Icon(Icons.upload_file, size: 16),
label: const Text('XLSM ጫን', style: TextStyle(fontSize: 12)),
),
),
);
},
),
// 6. የማህበሩ ደንቦች (PDF) መጫኛ
ListView.builder(
padding: const EdgeInsets.all(12),
itemCount: provider.policyDocs.length,
itemBuilder: (BuildContext ctx, int i) {
final doc = provider.policyDocs[i];
final hasFile = doc.fileName != null && doc.fileName!.isNotEmpty;
return Card(
margin: const EdgeInsets.only(bottom: 10),
child: ListTile(
leading: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 32),
title: Text(doc.titleAm, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
subtitle: Text(
hasFile ? 'የተጫነ ፋይል: ${doc.fileName}' : 'ምንም PDF ፋይል አልተጫነም',
style: TextStyle(fontSize: 12, color: hasFile ? Colors.teal : Colors.grey),
),
trailing: ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
onPressed: () => _pickAndSaveFile(context, provider, doc.key, false),
icon: const Icon(Icons.upload_file, size: 16),
label: const Text('PDF ጫን', style: TextStyle(fontSize: 12)),
),
),
);
},
),
],
),
),
);
}
}


