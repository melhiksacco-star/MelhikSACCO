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
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('ዝጋ', style: TextStyle(color: Color(0xFFE5B822)))),
        ],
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
final pendingMembersCount = provider.members.where((m) => !m.isApproved).length;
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
Tab(text: '${isAm ? "አባላት መዝገብ" : "Members"} (${provider.members.length}${pendingMembersCount > 0 ? " | +$pendingMembersCount" : ""})'),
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
// 1. ገቢና ወጪ መቆጣጠሪያ
_FinancialLedgerTab(provider: provider, isAm: isAm),
// 2. የአባላት ሙሉ መረጃ መመልከቻ፣ ማጽደቂያ እና ማስተካከያ
_MembersDirectoryTab(provider: provider, isAm: isAm, onShowImage: (t, p) => _showImageDialog(context, t, p)),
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
// 5. የወጪ መዝገብ
Stack(
children: [
provider.expenses.isEmpty
? const Center(child: Text('የተመዘገበ ወጪ የለም', style: TextStyle(color: Colors.white70)))
: ListView.builder(
padding: const EdgeInsets.fromLTRB(10, 10, 10, 80),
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
Positioned(
right: 16,
bottom: 16,
child: FloatingActionButton.extended(
backgroundColor: const Color(0xFF0F6B4B),
onPressed: () => _showAddExpenseDialog(context, provider),
icon: const Icon(Icons.add, color: Color(0xFFE5B822)),
label: const Text('ወጪ መዝግብ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
),
),
],
),
// 6. ስለ ማኅበሩ ዋና ዋና ርዕሶች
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
// 7. Excel / XLSM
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
class _MembersDirectoryTab extends StatefulWidget {
final SaccoProvider provider;
final bool isAm;
final void Function(String title, String? path) onShowImage;
const _MembersDirectoryTab({required this.provider, required this.isAm, required this.onShowImage});
@override
State<_MembersDirectoryTab> createState() => _MembersDirectoryTabState();
}
class _MembersDirectoryTabState extends State<_MembersDirectoryTab> {
final _searchCtrl = TextEditingController();
bool _showOnlyPending = false;
void _openMemberFullDetailsAndEdit(BuildContext context, MemberModel m) {
final fAmCtrl = TextEditingController(text: m.firstNameAm);
final mAmCtrl = TextEditingController(text: m.fatherNameAm);
final lAmCtrl = TextEditingController(text: m.grandFatherNameAm);
final fEnCtrl = TextEditingController(text: m.firstNameEn);
final mEnCtrl = TextEditingController(text: m.fatherNameEn);
final lEnCtrl = TextEditingController(text: m.grandFatherNameEn);
final phoneCtrl = TextEditingController(text: m.phone);
final cityAmCtrl = TextEditingController(text: m.cityAm);
final subCityAmCtrl = TextEditingController(text: m.subCityAm);
final woredaAmCtrl = TextEditingController(text: m.woredaAm);
final occCtrl = TextEditingController(text: m.occupation);
final pinCtrl = TextEditingController(text: m.pin);
final benNameAmCtrl = TextEditingController(text: m.benFirstNameAm);
final benFatherAmCtrl = TextEditingController(text: m.benFatherNameAm);
final benGrandAmCtrl = TextEditingController(text: m.benGrandFatherNameAm);
final benPhoneCtrl = TextEditingController(text: m.benPhone);
final benRelCtrl = TextEditingController(text: m.benRelationship);
final savingsCtrl = TextEditingController(text: m.savings.toStringAsFixed(2));
final sharesCtrl = TextEditingController(text: m.sharesCount.toString());
final loanTakenCtrl = TextEditingController(text: m.loanTaken.toStringAsFixed(2));
final loanPaidCtrl = TextEditingController(text: m.loanPaid.toStringAsFixed(2));
final divCtrl = TextEditingController(text: m.dividend.toStringAsFixed(2));
bool isAdminRole = m.isAdmin;
bool isApprovedStatus = m.isApproved;
bool isEditing = false;
showDialog(
context: context,
builder: (BuildContext ctx) => StatefulBuilder(
builder: (BuildContext ctx, StateSetter setDlgState) {
Widget fieldBox(String label, TextEditingController ctrl, {bool isNum = false}) {
return Padding(
padding: const EdgeInsets.only(bottom: 8),
child: TextField(
controller: ctrl,
readOnly: !isEditing,
keyboardType: isNum ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
style: TextStyle(color: isEditing ? Colors.white : Colors.white70, fontSize: 12.5),
decoration: InputDecoration(
labelText: label,
labelStyle: const TextStyle(color: Color(0xFFE5B822), fontSize: 11),
filled: true,
fillColor: isEditing ? const Color(0xFF0D1117) : const Color(0xFF161B22),
contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
),
),
);
}
return AlertDialog(
backgroundColor: const Color(0xFF161B22),
title: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Expanded(
child: Text(
'${m.fullNameAm}\n(${m.id})',
style: const TextStyle(color: Color(0xFFE5B822), fontSize: 14, fontWeight: FontWeight.bold),
),
),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: isEditing ? Colors.orange.shade800 : const Color(0xFF0F6B4B),
foregroundColor: Colors.white,
padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
),
onPressed: () => setDlgState(() => isEditing = !isEditing),
icon: Icon(isEditing ? Icons.lock_open : Icons.edit, size: 15),
label: Text(isEditing ? 'በማስተካከል ላይ' : 'አስተካክል (Edit)', style: const TextStyle(fontSize: 11.5)),
),
],
),
content: SizedBox(
width: double.maxFinite,
height: 440,
child: SingleChildScrollView(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceEvenly,
children: [
GestureDetector(
onTap: () => widget.onShowImage('የአባል ፎቶ', m.photoPath),
child: Column(
children: [
CircleAvatar(
radius: 28,
backgroundImage: m.photoPath != null ? FileImage(File(m.photoPath!)) : null,
child: m.photoPath == null ? const Icon(Icons.person) : null,
),
const SizedBox(height: 4),
const Text('የአባል ፎቶ', style: TextStyle(color: Colors.white60, fontSize: 10)),
],
),
),
GestureDetector(
onTap: () => widget.onShowImage('የወራሽ ፎቶ', m.benPhotoPath),
child: Column(
children: [
CircleAvatar(
radius: 28,
backgroundImage: m.benPhotoPath != null ? FileImage(File(m.benPhotoPath!)) : null,
child: m.benPhotoPath == null ? const Icon(Icons.person_outline) : null,
),
const SizedBox(height: 4),
const Text('የወራሽ ፎቶ', style: TextStyle(color: Colors.white60, fontSize: 10)),
],
),
),
],
),
const Divider(color: Colors.white24),
const Text('1. የአባል መሰረታዊ መረጃ', style: TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 12.5)),
const SizedBox(height: 6),
Text('የብድር መለያ: ${m.loanAccountId} | FAN: ${m.faydaFan}', style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
Text('የትውልድ ቀን: ${m.dobEthiopian} (EC) / ${m.dobGregorian} (GC) | ዕድሜ: ${m.age} | ጾታ: ${m.genderAm}',
style: const TextStyle(color: Colors.white60, fontSize: 11)),
const SizedBox(height: 8),
Row(children: [Expanded(child: fieldBox('ስም (አማ)', fAmCtrl)), const SizedBox(width: 6), Expanded(child: fieldBox('First Name', fEnCtrl))]),
Row(children: [Expanded(child: fieldBox('የአባት ስም (አማ)', mAmCtrl)), const SizedBox(width: 6), Expanded(child: fieldBox('Father Name', mEnCtrl))]),
Row(children: [Expanded(child: fieldBox('የአያት ስም (አማ)', lAmCtrl)), const SizedBox(width: 6), Expanded(child: fieldBox('Grandfather', lEnCtrl))]),
Row(children: [Expanded(child: fieldBox('ስልክ (9 አሃዝ)', phoneCtrl, isNum: true)), const SizedBox(width: 6), Expanded(child: fieldBox('PIN (4 አሃዝ)', pinCtrl, isNum: true))]),
Row(children: [
Expanded(child: fieldBox('ከተማ', cityAmCtrl)),
const SizedBox(width: 6),
Expanded(child: fieldBox('ክ/ከተማ', subCityAmCtrl)),
const SizedBox(width: 6),
Expanded(child: fieldBox('ወረዳ', woredaAmCtrl)),
]),
fieldBox('የሥራ ዘርፍ (Occupation)', occCtrl),
const Divider(color: Colors.white24),
const Text('2. የሂሳብና ፋይናንስ መረጃ (ETB)', style: TextStyle(color: Color(0xFF3FB950), fontWeight: FontWeight.bold, fontSize: 12.5)),
const SizedBox(height: 6),
Row(children: [Expanded(child: fieldBox('ጠቅላላ ቁጠባ (Savings)', savingsCtrl, isNum: true)), const SizedBox(width: 6), Expanded(child: fieldBox('የዕጣ ብዛት (Shares)', sharesCtrl, isNum: true))]),
Row(children: [Expanded(child: fieldBox('የተወሰደ ብድር (Loan Taken)', loanTakenCtrl, isNum: true)), const SizedBox(width: 6), Expanded(child: fieldBox('የተከፈለ ብድር (Loan Paid)', loanPaidCtrl, isNum: true))]),
fieldBox('የትርፍ ክፍፍል (Dividend ETB)', divCtrl, isNum: true),
const Divider(color: Colors.white24),
const Text('3. የወራሽ መረጃ (Beneficiary)', style: TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 12.5)),
const SizedBox(height: 6),
Row(children: [
Expanded(child: fieldBox('የወራሽ ስም', benNameAmCtrl)),
const SizedBox(width: 6),
Expanded(child: fieldBox('የአባት ስም', benFatherAmCtrl)),
const SizedBox(width: 6),
Expanded(child: fieldBox('የአያት ስም', benGrandAmCtrl)),
]),
Row(children: [Expanded(child: fieldBox('የወራሽ ስልክ', benPhoneCtrl, isNum: true)), const SizedBox(width: 6), Expanded(child: fieldBox('ዝምድና', benRelCtrl))]),
const Divider(color: Colors.white24),
SwitchListTile(
contentPadding: EdgeInsets.zero,
activeColor: const Color(0xFF3FB950),
title: const Text('አባልነቱ የጸደቀ (Approved)', style: TextStyle(color: Colors.white, fontSize: 12.5)),
value: isApprovedStatus,
onChanged: isEditing ? (v) => setDlgState(() => isApprovedStatus = v) : null,
),
SwitchListTile(
contentPadding: EdgeInsets.zero,
activeColor: const Color(0xFFE5B822),
title: const Text('የአስተዳዳሪነት ፈቃድ (Admin Access)', style: TextStyle(color: Colors.white, fontSize: 12.5)),
value: isAdminRole,
onChanged: isEditing && !m.isSuperAdmin ? (v) => setDlgState(() => isAdminRole = v) : null,
),
],
),
),
),
actions: [
TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('ዝጋ', style: TextStyle(color: Colors.white70))),
if (isEditing)
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
onPressed: () async {
m.firstNameAm = fAmCtrl.text.trim();
m.fatherNameAm = mAmCtrl.text.trim();
m.grandFatherNameAm = lAmCtrl.text.trim();
m.firstNameEn = fEnCtrl.text.trim();
m.fatherNameEn = mEnCtrl.text.trim();
m.grandFatherNameEn = lEnCtrl.text.trim();
m.phone = phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
m.cityAm = cityAmCtrl.text.trim();
m.subCityAm = subCityAmCtrl.text.trim();
m.woredaAm = woredaAmCtrl.text.trim();
m.occupation = occCtrl.text.trim();
if (pinCtrl.text.trim().length == 4) m.pin = pinCtrl.text.trim();
m.savings = double.tryParse(savingsCtrl.text.replaceAll(',', '').trim()) ?? m.savings;
m.sharesCount = int.tryParse(sharesCtrl.text.trim()) ?? m.sharesCount;
m.loanTaken = double.tryParse(loanTakenCtrl.text.replaceAll(',', '').trim()) ?? m.loanTaken;
m.loanPaid = double.tryParse(loanPaidCtrl.text.replaceAll(',', '').trim()) ?? m.loanPaid;
m.dividend = double.tryParse(divCtrl.text.replaceAll(',', '').trim()) ?? m.dividend;
m.benFirstNameAm = benNameAmCtrl.text.trim();
m.benFatherNameAm = benFatherAmCtrl.text.trim();
m.benGrandFatherNameAm = benGrandAmCtrl.text.trim();
m.benPhone = benPhoneCtrl.text.replaceAll(RegExp(r'\D'), '');
m.benRelationship = benRelCtrl.text.trim();
m.isApproved = isApprovedStatus;
m.isAdmin = isAdminRole;
await widget.provider.updateMember(m);
if (!ctx.mounted) return;
Navigator.of(ctx).pop();
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('የ${m.fullNameAm} (${m.id}) መረጃ ተሻሽሏል!'), backgroundColor: const Color(0xFF0F6B4B)),
);
},
icon: const Icon(Icons.save, size: 16),
label: const Text('አስቀምጥ (Save)'),
),
],
);
},
),
);
}
@override
Widget build(BuildContext context) {
final q = _searchCtrl.text.trim().toLowerCase();
final filtered = widget.provider.members.where((m) {
if (_showOnlyPending && m.isApproved) return false;
if (q.isEmpty) return true;
return m.id.toLowerCase().contains(q) ||
m.loanAccountId.toLowerCase().contains(q) ||
m.fullNameAm.toLowerCase().contains(q) ||
m.fullNameEn.toLowerCase().contains(q) ||
m.phone.contains(q);
}).toList();
return Column(
children: [
Padding(
padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
child: Row(
children: [
Expanded(
child: TextField(
controller: _searchCtrl,
style: const TextStyle(color: Colors.white, fontSize: 13),
onChanged: (String _) => setState(() {}),
decoration: InputDecoration(
hintText: widget.isAm ? 'በስም፣ መለያ (MLK/...) ወይም ስልክ ይፈልጉ...' : 'Search by Name, ID or Phone...',
hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
prefixIcon: const Icon(Icons.search, color: Color(0xFFE5B822), size: 20),
filled: true,
fillColor: const Color(0xFF161B22),
contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
),
),
),
const SizedBox(width: 8),
FilterChip(
label: Text(widget.isAm ? 'ያልጸደቁ' : 'Pending', style: const TextStyle(color: Colors.white, fontSize: 11.5)),
selected: _showOnlyPending,
selectedColor: const Color(0xFF0F6B4B),
onSelected: (v) => setState(() => _showOnlyPending = v),
),
],
),
),
Expanded(
child: filtered.isEmpty
? const Center(child: Text('ምንም አባል አልተገኘም', style: TextStyle(color: Colors.white70)))
: ListView.builder(
padding: const EdgeInsets.all(10),
itemCount: filtered.length,
itemBuilder: (BuildContext ctx, int i) {
final m = filtered[i];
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
onTap: () => widget.onShowImage(m.fullNameAm, m.photoPath),
child: CircleAvatar(
radius: 24,
backgroundImage: m.photoPath != null ? FileImage(File(m.photoPath!)) : null,
child: m.photoPath == null ? const Icon(Icons.person) : null,
),
),
const SizedBox(width: 10),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('${m.fullNameAm} (${m.id})', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13.5)),
Text('ብድር: ${m.loanAccountId} | ስልክ: +251 ${m.phone}', style: const TextStyle(fontSize: 11.5, color: Color(0xFFE5B822))),
Text(
'ቁጠባ: ${FormatUtils.money(m.savings)} ETB | ዕጣ: ${m.sharesCount} | ቀሪ ብድር: ${FormatUtils.money(m.remainingLoan)}',
style: const TextStyle(fontSize: 11.5, color: Color(0xFF3FB950)),
),
],
),
),
],
),
const Divider(color: Colors.white24),
Row(
mainAxisAlignment: MainAxisAlignment.end,
children: [
if (!m.isApproved) ...[
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
onPressed: () => widget.provider.approveMember(m.id),
icon: const Icon(Icons.check, size: 15),
label: const Text('አጽድቅ', style: TextStyle(fontSize: 11.5)),
),
const SizedBox(width: 8),
],
OutlinedButton.icon(
style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFE5B822), side: const BorderSide(color: Color(0xFFE5B822))),
onPressed: () => _openMemberFullDetailsAndEdit(context, m),
icon: const Icon(Icons.visibility, size: 15),
label: const Text('ሙሉ መረጃ እይ / አስተካክል', style: TextStyle(fontSize: 11.5)),
),
],
),
],
),
),
);
},
),
),
],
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


