import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sacco_models.dart';
import '../services/export_service.dart';
import '../services/sacco_provider.dart';
import '../utils/format_utils.dart';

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
    final spentByCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: const Text('አዲስ የወጪ መመዝገቢያ', style: TextStyle(color: Color(0xFFE5B822), fontSize: 15, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountCtrl,
                style: const TextStyle(color: Colors.white),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'የወጣው ገንዘብ መጠን (ETB)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: reasonCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'የወጪው ምክንያት (Reason)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: spentByCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'ወጪውን ያወጣው አካል (Spent By)', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('ሰርዝ')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
            onPressed: () {
              final amt = double.tryParse(amountCtrl.text.replaceAll(',', '').trim()) ?? 0.0;
              if (reasonCtrl.text.trim().isNotEmpty && spentByCtrl.text.trim().isNotEmpty && amt > 0) {
                provider.addExpense(ExpenseModel(
                  id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
                  reason: reasonCtrl.text.trim(),
                  amount: amt,
                  spentBy: spentByCtrl.text.trim(),
                  approvedBy: provider.currentUser?.fullNameAm ?? 'Admin',
                  date: DateTime.now().toString().split(' ')[0],
                ));
                Navigator.of(ctx).pop();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('እባክዎ መጠን፣ ምክንያት እና ያወጣውን አካል በሙሉ ያስገቡ!'), backgroundColor: Colors.redAccent),
                );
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

  void _openExcelContentDialog(BuildContext context, SaccoProvider provider, PolicyDocModel doc) {
    final rows = provider.uploadedExcelTables[doc.key] ?? [];
    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: Text(doc.titleAm, style: const TextStyle(color: Color(0xFFE5B822), fontSize: 15, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          height: 360,
          child: doc.fileName == null || doc.fileName!.isEmpty
              ? const Center(child: Text('ምንም ፋይል አልተጫነም፤ መጀመሪያ ፋይል ይጫኑ።', style: TextStyle(color: Colors.white70)))
              : rows.isEmpty
                  ? Center(
                      child: Text(
                        'የተጫነ ፋይል: ${doc.fileName}\n\n(ማሳሰቢያ: .xlsm / .xlsx ፋይሉን በCSV ፎርማት ሲያስቀምጡ ሠንጠረዡ እዚህ በቀጥታ ይታያል)',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SingleChildScrollView(
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(const Color(0xFF0F6B4B)),
                          columns: rows.first
                              .map((h) => DataColumn(label: Text(h, style: const TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 12))))
                              .toList(),
                          rows: rows.skip(1).map((r) {
                            return DataRow(
                              cells: List.generate(
                                rows.first.length,
                                (idx) => DataCell(Text(idx < r.length ? r[idx] : '-', style: const TextStyle(color: Colors.white, fontSize: 11.5))),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('ዝጋ', style: TextStyle(color: Color(0xFFE5B822)))),
        ],
      ),
    );
  }

  Future<void> _openPdfSamplePreview(BuildContext context, PolicyDocModel doc) async {
    if (doc.filePath == null || doc.filePath!.isEmpty || !File(doc.filePath!).existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ምንም የተጫነ PDF ፋይል አልተገኘም')));
      return;
    }
    await ExportService.openPdfPreviewAndDownload(
      context,
      title: doc.titleAm,
      fileName: doc.fileName ?? '${doc.key}.pdf',
      buildBytes: () => File(doc.filePath!).readAsBytes(),
    );
  }

  Widget _buildInteractiveCard({
    required PolicyDocModel doc,
    required IconData icon,
    required String uploadLabel,
    required VoidCallback onCardTap,
    required VoidCallback onUploadTap,
  }) {
    final hasFile = doc.fileName != null && doc.fileName!.isNotEmpty;
    return InkWell(
      onTap: onCardTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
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
                  decoration: BoxDecoration(color: const Color(0xFF0F6B4B).withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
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
                        hasFile ? 'የተጫነ: ${doc.fileName} (ውስጡን ለማየት ይንኩ)' : 'ምንም ፋይል አልተጫነም',
                        style: TextStyle(fontSize: 11.5, color: hasFile ? const Color(0xFF3FB950) : Colors.white54),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFFE5B822)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (hasFile) ...[
                  Expanded(
                    child: OutlinedButton.icon(
style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFE5B822), side: const BorderSide(color: Color(0xFFE5B822))),
onPressed: onCardTap,
icon: const Icon(Icons.visibility, size: 16),
label: const Text('ክፈትና እይ', style: TextStyle(fontSize: 12)),
),
),
const SizedBox(width: 8),
],
Expanded(
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
onPressed: onUploadTap,
icon: const Icon(Icons.upload_file, size: 16, color: Color(0xFFE5B822)),
label: Text(uploadLabel, style: const TextStyle(fontSize: 12)),
),
),
],
),
],
),
),
);
}
@override
Widget build(BuildContext context) {
final provider = context.watch();
final isAm = provider.isAmharic;
final pendingMembers = provider.members.where((m) => !m.isApproved).toList();
final pendingPayments = provider.paymentRequests.where((p) => !p.isApproved).toList();
final pendingLoans = provider.loanRequests.where((l) => !l.isApproved).toList();
return DefaultTabController(
length: 7,
child: Scaffold(
backgroundColor: const Color(0xFF0D1117),
appBar: AppBar(
backgroundColor: const Color(0xFF161B22),
foregroundColor: const Color(0xFFE5B822),
title: Text(isAm ? 'የአስተዳዳሪ መቆጣጠሪያ' : 'Admin Control'),
actions: [
TextButton.icon(
onPressed: provider.toggleLanguage,
icon: const Icon(Icons.language, color: Color(0xFFE5B822), size: 18),
label: Text(isAm ? 'EN' : 'አማ', style: const TextStyle(color: Colors.white, fontSize: 12)),
),
IconButton(
icon: const Icon(Icons.download),
tooltip: 'CSV Export',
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
Tab(text: isAm ? 'ገቢና ወጪ መቆጣጠሪያ' : 'Income & Expense Ledger'),
Tab(text: '${isAm ? "አባላት" : "Members"} (${pendingMembers.length})'),
Tab(text: '${isAm ? "ክፍያዎች" : "Payments"} (${pendingPayments.length})'),
Tab(text: '${isAm ? "ብድር" : "Loans"} (${pendingLoans.length})'),
Tab(text: isAm ? 'የወጪ መዝገብ' : 'Expenses'),
Tab(text: isAm ? 'ስለ ማኅበሩ (ዋና ዋና ርዕሶች)' : 'About Society Topics'),
Tab(text: isAm ? 'Excel / XLSM' : 'Excel / XLSM'),
],
),
),
body: TabBarView(
children: [
// 1. አጠቃላይ ገቢና ወጪ መቆጣጠሪያ ማስያና መመልከቻ ገጽ
_FinancialLedgerTab(provider: provider, isAm: isAm),
// 2. አባላት ማጽደቂያ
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
Text('የብድር መለያ: ${m.loanAccountId}', style: const TextStyle(fontSize: 11.5, color: Color(0xFFE5B822))),
Text('FAN: ${m.faydaFan} | ስልክ: +251 ${m.phone}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
],
),
),
],
),
const Divider(color: Colors.white24),
Text('አድራሻ: ${m.fullAddressAm} | ጾታ: ${m.genderAm} | ዕድሜ: ${m.age}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
Text('ወራሽ: ${m.benFullNameAm} (${m.benRelationship}) - +251 ${m.benPhone}', style: const TextStyle(fontSize: 12, color: Color(0xFFE5B822))),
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
// 3. ክፍያዎች ማጽደቂያ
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
Text('ጠቅላላ: ${FormatUtils.money(p.amount)} | የባንክ ክፍያ: -${FormatUtils.money(p.bankServiceCharge)} | የተጣራ: ${FormatUtils.money(p.netAmount)} ETB',
style: const TextStyle(fontSize: 12, color: Color(0xFFE5B822), fontWeight: FontWeight.bold)),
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
// 4. ብድር ማጽደቂያ
pendingLoans.isEmpty
? const Center(child: Text('ማጽደቅ የሚጠብቅ ብድር የለም', style: TextStyle(color: Colors.white70)))
: ListView.builder(
padding: const EdgeInsets.all(10),
itemCount: pendingLoans.length,
itemBuilder: (BuildContext ctx, int i) {
final l = pendingLoans[i];
final guarantorApproved = l.guarantorStatus == 'approved';
return Card(
color: const Color(0xFF161B22),
child: ListTile(
title: Text('${l.memberName} (${l.loanAccountId}) - ${FormatUtils.money(l.amount)} ETB', style: const TextStyle(color: Colors.white, fontSize: 13)),
subtitle: Text(
'${l.loanType} (${l.interestRate}%) | ዋስ: ${l.guarantorId} (${l.guarantorStatus.toUpperCase()})\nተመላሽ: ${FormatUtils.money(l.totalReturn)} ETB',
style: TextStyle(color: guarantorApproved ? const Color(0xFF3FB950) : Colors.orangeAccent, fontSize: 11.5),
),
isThreeLine: true,
trailing: ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: guarantorApproved ? const Color(0xFF0F6B4B) : Colors.grey.shade800,
foregroundColor: Colors.white,
),
onPressed: guarantorApproved ? () => provider.approveLoan(l.id) : null,
child: Text(guarantorApproved ? 'አጽድቅ' : 'ዋስ አላጸደቀም', style: const TextStyle(fontSize: 11)),
),
),
);
},
),
// 5. የወጪ መዝገብ (መጠን፣ ምክንያት፣ ያወጣው አካል)
Scaffold(
backgroundColor: const Color(0xFF0D1117),
floatingActionButton: FloatingActionButton.extended(
backgroundColor: const Color(0xFF0F6B4B),
onPressed: () => _showAddExpenseDialog(context, provider),
icon: const Icon(Icons.add, color: Color(0xFFE5B822)),
label: const Text('ወጪ መዝግብ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
margin: const EdgeInsets.only(bottom: 8),
child: ListTile(
leading: const CircleAvatar(backgroundColor: Colors.redAccent, child: Icon(Icons.receipt_long, color: Colors.white, size: 18)),
title: Text('ምክንያት: ${e.reason}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5)),
subtitle: Text('ያወጣው አካል: ${e.spentBy} | ያጸደቀው: ${e.approvedBy}\nቀን: ${e.date}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
isThreeLine: true,
trailing: Text('${FormatUtils.money(e.amount)} ETB', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 13)),
),
);
},
),
),
// 6. ስለ ማኅበሩ ላይ ያሉት ዋና ዋና ርዕሶች (በክሊክ የሚከፈቱ)
ListView.builder(
padding: const EdgeInsets.all(12),
itemCount: provider.policyDocs.length,
itemBuilder: (BuildContext ctx, int i) {
final doc = provider.policyDocs[i];
return _buildInteractiveCard(
doc: doc,
icon: Icons.menu_book_rounded,
uploadLabel: 'PDF ጫን / ቀይር',
onCardTap: () => _openPdfSamplePreview(context, doc),
onUploadTap: () => _pickAndSaveFile(context, provider, doc.key, false),
);
},
),
// 7. Excel / XLSM መጫኛና መመልከቻ
ListView.builder(
padding: const EdgeInsets.all(12),
itemCount: provider.excelDocs.length,
itemBuilder: (BuildContext ctx, int i) {
final doc = provider.excelDocs[i];
return _buildInteractiveCard(
doc: doc,
icon: Icons.table_chart_rounded,
uploadLabel: 'Excel / XLSM ጫን',
onCardTap: () => _openExcelContentDialog(context, provider, doc),
onUploadTap: () => _pickAndSaveFile(context, provider, doc.key, true),
);
},
),
],
),
),
);
}
}
class _FinancialLedgerTab extends StatefulWidget {
final SaccoProvider provider;
final bool isAm;
const _FinancialLedgerTab({required this.provider, required this.isAm});
@override
State<_FinancialLedgerTab> createState() => _FinancialLedgerTabState();
}
const SizedBox(height: 10),
                TextField(
                  controller: _simIncomeCtrl,
        class _FinancialLedgerTabState extends State<_FinancialLedgerTab> {
final _simIncomeCtrl = TextEditingController();
final _simExpenseCtrl = TextEditingController();
@override
Widget build(BuildContext context) {
final p = widget.provider;
final isAm = widget.isAm;
final simInc = double.tryParse(_simIncomeCtrl.text.replaceAll(',', '').trim()) ?? 0.0;
final simExp = double.tryParse(_simExpenseCtrl.text.replaceAll(',', '').trim()) ?? 0.0;
final projectedNet = (p.totalSocietyCapital + simInc) - simExp;
return SingleChildScrollView(
padding: const EdgeInsets.all(14),
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
gradient: const LinearGradient(colors: [Color(0xFF0F6B4B), Color(0xFF161B22)]),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: const Color(0xFFE5B822), width: 1.2),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
isAm ? 'የማኅበሩ አጠቃላይ የፋይናንስ ሚዛን (Net Capital)' : 'Society Net Capital Balance',
style: const TextStyle(color: Colors.white70, fontSize: 12),
),
const SizedBox(height: 6),
Text(
'${FormatUtils.money(p.totalSocietyCapital)} ETB',
style: const TextStyle(color: Color(0xFFE5B822), fontSize: 22, fontWeight: FontWeight.bold),
),
],
),
),
const SizedBox(height: 14),
Container(
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: const Color(0xFF161B22),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: Colors.grey.shade800),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(isAm ? '1. ዝርዝር የገቢ ምንጮች (Total Income)' : '1. Income Breakdown',
style: const TextStyle(color: Color(0xFF3FB950), fontWeight: FontWeight.bold, fontSize: 14)),
const Divider(color: Colors.white24),
_ledgerRow(isAm ? 'ጠቅላላ የአባላት ቁጠባ:' : 'Members Savings:', '${FormatUtils.money(p.totalSocietySavings)} ETB', Colors.white),
_ledgerRow(isAm ? 'ጠቅላላ የዕጣ ካፒታል:' : 'Members Share Capital:', '${FormatUtils.money(p.totalSocietyShares)} ETB', Colors.white),
_ledgerRow(isAm ? 'ከብድር ወለድ የተገኘ ገቢ:' : 'Loan Interest Income:', '${FormatUtils.money(p.totalLoanInterestIncome)} ETB', Colors.white),
const Divider(color: Colors.white24),
_ledgerRow(isAm ? 'ጠቅላላ ገቢ (Total Income):' : 'Total Income:', '${FormatUtils.money(p.totalSocietyIncome)} ETB', const Color(0xFF3FB950)),
],
),
),
const SizedBox(height: 12),
Container(
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: const Color(0xFF161B22),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: Colors.grey.shade800),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(isAm ? '2. ወጪዎችና የተሰራጩ ብድሮች' : '2. Expenses & Disbursed Loans',
style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14)),
const Divider(color: Colors.white24),
_ledgerRow(isAm ? 'ጠቅላላ አስተዳደራዊ ወጪ:' : 'Total Admin Expenses:', '${FormatUtils.money(p.totalSocietyExpenses)} ETB', Colors.redAccent),
_ledgerRow(isAm ? 'ለአባላት የተሰራጨ ብድር:' : 'Loans Disbursed:', '${FormatUtils.money(p.totalSocietyLoansDisbursed)} ETB', Colors.orangeAccent),
],
),
),
const SizedBox(height: 14),
// የገቢና ወጪ መቆጣጠሪያ ማስያ (What-If Financial Calculator)
class _FinancialLedgerTabState extends State<_FinancialLedgerTab> {
  final _simIncomeCtrl = TextEditingController();
  final _simExpenseCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;
    final isAm = widget.isAm;

    final simInc = double.tryParse(_simIncomeCtrl.text.replaceAll(',', '').trim()) ?? 0.0;
    final simExp = double.tryParse(_simExpenseCtrl.text.replaceAll(',', '').trim()) ?? 0.0;
    final projectedNet = (p.totalSocietyCapital + simInc) - simExp;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0F6B4B), Color(0xFF161B22)]),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5B822), width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAm ? 'የማኅበሩ አጠቃላይ የፋይናንስ ሚዛን (Net Capital)' : 'Society Net Capital Balance',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  '${FormatUtils.money(p.totalSocietyCapital)} ETB',
                  style: const TextStyle(color: Color(0xFFE5B822), fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF161B22),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade800),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAm ? '1. ዝርዝር የገቢ ምንጮች (Total Income)' : '1. Income Breakdown',
                  style: const TextStyle(color: Color(0xFF3FB950), fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const Divider(color: Colors.white24),
                _ledgerRow(isAm ? 'ጠቅላላ የአባላት ቁጠባ:' : 'Members Savings:', '${FormatUtils.money(p.totalSocietySavings)} ETB', Colors.white),
                _ledgerRow(isAm ? 'ጠቅላላ የዕጣ ካፒታል:' : 'Members Share Capital:', '${FormatUtils.money(p.totalSocietyShares)} ETB', Colors.white),
                _ledgerRow(isAm ? 'ከብድር ወለድ የተገኘ ገቢ:' : 'Loan Interest Income:', '${FormatUtils.money(p.totalLoanInterestIncome)} ETB', Colors.white),
                const Divider(color: Colors.white24),
                _ledgerRow(isAm ? 'ጠቅላላ ገቢ (Total Income):' : 'Total Income:', '${FormatUtils.money(p.totalSocietyIncome)} ETB', const Color(0xFF3FB950)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF161B22),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade800),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAm ? '2. ወጪዎችና የተሰራጩ ብድሮች' : '2. Expenses & Disbursed Loans',
                  style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const Divider(color: Colors.white24),
                _ledgerRow(isAm ? 'ጠቅላላ አስተዳደራዊ ወጪ:' : 'Total Admin Expenses:', '${FormatUtils.money(p.totalSocietyExpenses)} ETB', Colors.redAccent),
                _ledgerRow(isAm ? 'ለአባላት የተሰራጨ ብድር:' : 'Loans Disbursed:', '${FormatUtils.money(p.totalSocietyLoansDisbursed)} ETB', Colors.orangeAccent),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF161B22),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5B822).withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAm ? '3. የገቢና ወጪ መቆጣጠሪያ ማስያ (Budget Calculator)' : '3. Income & Expense Calculator',
                  style: const TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _simIncomeCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.white),
                  onChanged: (String _) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: isAm ? 'ታሳቢ ተጨማሪ ገቢ (ETB)' : 'Projected Additional Income (ETB)',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _simExpenseCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.white),
                  onChanged: (String _) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: isAm ? 'ታሳቢ ተጨማሪ ወጪ (ETB)' : 'Projected Additional Expense (ETB)',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const Divider(color: Colors.white24, height: 20),
                _ledgerRow(
                  isAm ? 'የተጣራ ቀሪ ካፒታል (Projected Net):' : 'Projected Net Balance:',
                  '${FormatUtils.money(projectedNet)} ETB',
                  projectedNet >= 0 ? const Color(0xFF3FB950) : Colors.redAccent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ledgerRow(String label, String val, Color valColor) {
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
