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
        backgroundColor: const Color(0xFF161B22),
        title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFE5B822))),
        content: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(path), fit: BoxFit.contain)),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('ዝጋ', style: TextStyle(color: Color(0xFFE5B822))))],
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context, SaccoProvider provider) {
    final reasonCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: const Text('አዲስ ወጪ መመዝገቢያ', style: TextStyle(color: Color(0xFFE5B822))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: reasonCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'የወጪው ምክንያት')),
            const SizedBox(height: 8),
            TextField(controller: amountCtrl, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'የገንዘብ መጠን (ብር)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('ሰርዝ')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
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

  Widget _buildUploadCard({
    required BuildContext context,
    required PolicyDocModel doc,
    required IconData icon,
    required String buttonLabel,
    required VoidCallback onUpload,
  }) {
    final hasFile = doc.fileName != null && doc.fileName!.isNotEmpty;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: hasFile ? const Color(0xFF0F6B4B) : Colors.grey.shade800, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F6B4B).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: const Color(0xFFE5B822), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doc.titleAm, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5)),
                    const SizedBox(height: 3),
                    Text(
                      hasFile ? 'የተጫነ ፋይል: ${doc.fileName}' : 'ምንም ፋይል አልተጫነም',
                      style: TextStyle(fontSize: 11.5, color: hasFile ? const Color(0xFF3FB950) : Colors.white54),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F6B4B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: onUpload,
              icon: const Icon(Icons.upload_file, size: 17, color: Color(0xFFE5B822)),
              label: Text(buttonLabel, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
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
        backgroundColor: const Color(0xFF0D1117),
        appBar: AppBar(
          backgroundColor: const Color(0xFF161B22),
          foregroundColor: const Color(0xFFE5B822),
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
            indicatorColor: const Color(0xFFE5B822),
            labelColor: const Color(0xFFE5B822),
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'አባላት (${pendingMembers.length})'),
              Tab(text: 'ክፍያዎች (${pendingPayments.length})'),
              Tab(text: 'ብድር (${pendingLoans.length})'),
              const Tab(text: 'ወጪዎች'),
              const Tab(text: 'Excel / XLSM መጫኛ'),
              const Tab(text: 'የማኅበሩ ደንቦች (PDF)'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // 1. አባላት ማጽደቂያ
            pendingMembers.isEmpty
                ? const Center(child: Text('ማጽደቅ የሚጠብቅ አዲስ አባል የለም', style: TextStyle(color: Colors.white70)))
                : ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: pendingMembers.length,
                    itemBuilder: (BuildContext ctx, int i) {
                      final m = pendingMembers[i];
                      return Card(
                        color: const Color(0xFF161B22),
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
                                        Text('${m.fullNameAm} (${m.id})', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
Text(m.fullNameEn, style: const TextStyle(fontSize: 12, color: Colors.white60)),
Text('FAN: ${m.faydaFan} | ስልክ: ${m.phone}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
],
),
),
],
),
const Divider(color: Colors.white24),
Text('አድራሻ: ${m.fullAddressAm} | ጾታ: ${m.genderAm} | ዕድሜ: ${m.age}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
Text('የሥራ ዘርፍ: ${m.occupation}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
Text('ወራሽ: ${m.benFullNameAm} (${m.benRelationship}) - ${m.benPhone}', style: const TextStyle(fontSize: 12, color: Color(0xFFE5B822))),
const SizedBox(height: 8),
Row(
mainAxisAlignment: MainAxisAlignment.end,
children: [
TextButton.icon(onPressed: () => _showImageDialog(context, 'የወራሽ ፎቶ', m.benPhotoPath), icon: const Icon(Icons.image, size: 16), label: const Text('የወራሽ ፎቶ')),
const SizedBox(width: 8),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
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
? const Center(child: Text('ማጽደቅ የሚጠብቅ ክፍያ የለም', style: TextStyle(color: Colors.white70)))
: ListView.builder(
padding: const EdgeInsets.all(10),
itemCount: pendingPayments.length,
itemBuilder: (BuildContext ctx, int i) {
final p = pendingPayments[i];
return Card(
color: const Color(0xFF161B22),
margin: const EdgeInsets.only(bottom: 10),
child: Padding(
padding: const EdgeInsets.all(12),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('${p.memberName} (${p.memberId})', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
Text('አይነት: ${p.type} | ቀን: ${p.paymentDate}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
Text('ደረሰኝ ቁጥር: ${p.receiptNo}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white70)),
const SizedBox(height: 4),
Text('ጠቅላላ: ${p.amount.toStringAsFixed(2)} | የባንክ ክፍያ: -${p.bankServiceCharge.toStringAsFixed(2)} | የተጣራ: ${p.netAmount.toStringAsFixed(2)} ብር', style: const TextStyle(fontSize: 12, color: Color(0xFFE5B822), fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
Row(
mainAxisAlignment: MainAxisAlignment.end,
children: [
TextButton.icon(onPressed: () => _showImageDialog(context, 'ደረሰኝ (${p.receiptNo})', p.receiptImagePath), icon: const Icon(Icons.receipt, size: 16), label: const Text('ደረሰኝ እይ')),
const SizedBox(width: 8),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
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
? const Center(child: Text('ማጽደቅ የሚጠብቅ ብድር የለም', style: TextStyle(color: Colors.white70)))
: ListView.builder(
padding: const EdgeInsets.all(10),
itemCount: pendingLoans.length,
itemBuilder: (BuildContext ctx, int i) {
final l = pendingLoans[i];
return Card(
color: const Color(0xFF161B22),
child: ListTile(
title: Text('${l.memberName} - ${l.amount.toStringAsFixed(2)} ብር', style: const TextStyle(color: Colors.white)),
subtitle: Text('ወራት: ${l.months} | ዋስ: ${l.guarantorId} | ተመላሽ: ${l.totalReturn.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white70)),
trailing: ElevatedButton(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
onPressed: () => provider.approveLoan(l.id),
child: const Text('አጽድቅ'),
),
),
);
},
),
// 4. ወጪዎች መዝገብ
Scaffold(
backgroundColor: const Color(0xFF0D1117),
floatingActionButton: FloatingActionButton(
backgroundColor: const Color(0xFF0F6B4B),
onPressed: () => _showAddExpenseDialog(context, provider),
child: const Icon(Icons.add, color: Color(0xFFE5B822)),
),
body: provider.expenses.isEmpty
? const Center(child: Text('የተመዘገበ ወጪ የለም', style: TextStyle(color: Colors.white70)))
: ListView.builder(
padding: const EdgeInsets.all(10),
itemCount: provider.expenses.length,
itemBuilder: (BuildContext ctx, int i) {
final e = provider.expenses[i];
return Card(
color: const Color(0xFF161B22),
child: ListTile(
title: Text(e.reason, style: const TextStyle(color: Colors.white)),
subtitle: Text('ቀን: ${e.date} | በ: ${e.spentBy}', style: const TextStyle(color: Colors.white70)),
trailing: Text('${e.amount.toStringAsFixed(2)} ብር', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
),
);
},
),
),
// 5. Excel / XLSM ፋይሎች መጫኛ (7ቱ ዘርፎች በስክሪንሾቱ ዲዛይን መሠረት)
ListView.builder(
padding: const EdgeInsets.all(12),
itemCount: provider.excelDocs.length,
itemBuilder: (BuildContext ctx, int i) {
final doc = provider.excelDocs[i];
return _buildUploadCard(
context: context,
doc: doc,
icon: Icons.table_chart_rounded,
buttonLabel: 'Excel / XLSM ጫን (Upload)',
onUpload: () => _pickAndSaveFile(context, provider, doc.key, true),
);
},
),
// 6. የማኅበሩ ደንቦች (PDF) መጫኛ
ListView.builder(
padding: const EdgeInsets.all(12),
itemCount: provider.policyDocs.length,
itemBuilder: (BuildContext ctx, int i) {
final doc = provider.policyDocs[i];
return _buildUploadCard(
context: context,
doc: doc,
icon: Icons.picture_as_pdf_rounded,
buttonLabel: 'PDF ጫን (Upload PDF)',
onUpload: () => _pickAndSaveFile(context, provider, doc.key, false),
);
},
),
],
),
),
);
}
}

