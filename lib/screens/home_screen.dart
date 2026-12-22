import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/sacco_models.dart';
import '../services/sacco_provider.dart';
import '../utils/format_utils.dart';
import '../widgets/member_header_banner.dart';
import 'admin_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _picker = ImagePicker();

  void _openPaymentDialog(BuildContext context, MemberModel user, bool isAm) {
    final dateCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    final grossCtrl = TextEditingController();
    final chargeCtrl = TextEditingController();
    final netCtrl = TextEditingController();
    String selectedType = 'ቁጠባ | Saving';
    String? receiptPath;
    String? receiptName;
    bool scanning = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setDlgState) {
          void parseText(String text, List<String> lines) {
            final foundDate = RegExp(r'\b(\d{1,2}[/-]\d{1,2}[/-]\d{2,4}|\d{4}[/-]\d{1,2}[/-]\d{1,2}|\d{1,2}\s+[A-Za-z]{3,9}\s+\d{4})\b').firstMatch(text)?.group(0) ?? '';
            final foundRef = RegExp(r'\b(FT\w{8,14}|[A-Z0-9]{10,16})\b').firstMatch(text.toUpperCase())?.group(0) ?? '';
            double totalPaid = 0.0, serviceCharge = 0.0;
            for (final line in lines) {
              final lower = line.toLowerCase();
              final amtMatch = RegExp(r'(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?|\d+\.\d{2})').firstMatch(line);
              if (amtMatch != null) {
                double val = double.tryParse(amtMatch.group(1)!.replaceAll(',', '')) ?? 0.0;
                if (lower.contains('charge') || lower.contains('fee') || lower.contains('commission') || lower.contains('vat') || lower.contains('አገልግሎት')) {
                  serviceCharge += val;
                } else if (lower.contains('amount') || lower.contains('transferred') || lower.contains('etb') || lower.contains('birr') || lower.contains('total')) {
                  if (val > totalPaid) totalPaid = val;
                }
              }
            }
            double netPaid = (totalPaid - serviceCharge) > 0 ? (totalPaid - serviceCharge) : 0.0;
            setDlgState(() {
              dateCtrl.text = foundDate;
              refCtrl.text = foundRef;
              grossCtrl.text = totalPaid > 0 ? totalPaid.toStringAsFixed(2) : '';
              chargeCtrl.text = serviceCharge.toStringAsFixed(2);
              netCtrl.text = netPaid > 0 ? netPaid.toStringAsFixed(2) : '';
            });
          }

          Future<void> scanImageReceipt() async {
            final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 100);
            if (picked == null) return;
            setDlgState(() {
              scanning = true;
              receiptPath = picked.path;
              receiptName = picked.name;
            });
            try {
              final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
              final recognized = await recognizer.processImage(InputImage.fromFilePath(picked.path));
              await recognizer.close();
              final lines = recognized.blocks.expand((b) => b.lines).map((l) => l.text.trim()).toList();
              parseText(recognized.text, lines);
            } finally {
              setDlgState(() => scanning = false);
            }
          }

          Future<void> scanPdfReceipt() async {
            final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
            if (res == null || res.files.single.path == null) return;
            setDlgState(() {
              scanning = true;
              receiptPath = res.files.single.path!;
              receiptName = res.files.single.name;
            });
            try {
              final bytes = await File(receiptPath!).readAsBytes();
              final readable = latin1.decode(bytes, allowInvalid: true).replaceAll(RegExp(r'[^\x20-\x7E\n]'), ' ');
              final lines = readable.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
              parseText(readable, lines);
            } finally {
              setDlgState(() => scanning = false);
            }
          }

          Widget lockedField(TextEditingController c, String label) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  controller: c,
                  readOnly: true,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white),
                  decoration: InputDecoration(
                    labelText: label,
                    labelStyle: const TextStyle(fontSize: 11, color: Colors.white70),
                    filled: true,
                    fillColor: const Color(0xFF0D1117),
                    suffixIcon: const Icon(Icons.lock, size: 13, color: Color(0xFFE5B822)),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                ),
              );

          return AlertDialog(
            backgroundColor: const Color(0xFF161B22),
            title: Text(
              isAm ? 'ክፍያ ማስገቢያ (ፎቶ ወይም PDF)' : 'Submit Payment (Image or PDF)',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFE5B822)),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    dropdownColor: const Color(0xFF161B22),
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    value: selectedType,
                    items: const [
                      DropdownMenuItem(value: 'ቁጠባ | Saving', child: Text('ቁጠባ | Saving')),
                      DropdownMenuItem(value: 'ዕጣ | Share', child: Text('ዕጣ | Share')),
                      DropdownMenuItem(value: 'ብድር መመለሻ | Loan Repay', child: Text('ብድር መመለሻ | Loan Repay')),
                    ],
                    onChanged: (v) => setDlgState(() => selectedType = v ?? 'ቁጠባ | Saving'),
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: isAm ? 'የክፍያ አይነት' : 'Payment Type',
                      labelStyle: const TextStyle(color: Color(0xFFE5B822)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
                          onPressed: scanning ? null : scanImageReceipt,
                          icon: const Icon(Icons.image, size: 16),
                          label: Text(isAm ? 'ፎቶ' : 'Image', style: const TextStyle(fontSize: 12)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
                          onPressed: scanning ? null : scanPdfReceipt,
                          icon: const Icon(Icons.picture_as_pdf, size: 16),
                          label: const Text('PDF', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                  if (receiptName != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(receiptName!, style: const TextStyle(color: Color(0xFF3FB950), fontSize: 11)),
                    ),
                  const SizedBox(height: 10),
                  lockedField(dateCtrl, isAm ? 'የተከፈለበት ቀን (Date)' : 'Payment Date'),
                  lockedField(refCtrl, isAm ? 'የደረሰኝ ቁጥር (Ref No)' : 'Receipt Ref No'),
                  lockedField(grossCtrl, isAm ? 'ጠቅላላ ክፍያ (Gross ETB)' : 'Gross Paid (ETB)'),
                  lockedField(chargeCtrl, isAm ? 'የባንክ አገልግሎት ክፍያ (Fee)' : 'Bank Service Charge'),
                  lockedField(netCtrl, isAm ? 'የተጣራ ክፍያ (Net ETB)' : 'Net Amount (ETB)'),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(isAm ? 'ሰርዝ' : 'Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: const Color(0xFFE5B822)),
                onPressed: () {
                  final net = double.tryParse(netCtrl.text) ?? 0.0;
                  if (receiptPath == null || dateCtrl.text.isEmpty || refCtrl.text.isEmpty || net <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(isAm ? 'ያልተሟላ መረጃ አለ! እባክዎ ትክክለኛ ደረሰኝ ያስገቡ።' : 'Incomplete receipt data!')),
                    );
                    return;
                  }
Provider.of(context, listen: false).submitPayment(PaymentRequestModel(
id: 'PAY-${DateTime.now().millisecondsSinceEpoch}',
memberId: user.id,
memberName: user.fullNameAm.isNotEmpty ? user.fullNameAm : user.fullNameEn,
type: selectedType,
amount: double.tryParse(grossCtrl.text) ?? net,
bankServiceCharge: double.tryParse(chargeCtrl.text) ?? 0.0,
netAmount: net,
receiptNo: refCtrl.text,
paymentDate: dateCtrl.text,
receiptImagePath: receiptPath,
isApproved: false,
));
Navigator.of(ctx).pop();
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text(isAm ? 'ክፍያው ለአስተዳዳሪ ማረጋገጫ ተልኳል!' : 'Payment sent for admin approval!')),
);
},
child: Text(isAm ? 'ላክ (Submit)' : 'Submit'),
),
],
);
},
),
);
}
@override
Widget build(BuildContext context) {
final provider = Provider.of(context);
final user = provider.currentUser;
final isAm = provider.isAmharic;
if (user == null) {
return const LoginScreen();
}
return Scaffold(
backgroundColor: const Color(0xFF0D1117),
appBar: AppBar(
backgroundColor: const Color(0xFF161B22),
foregroundColor: const Color(0xFFE5B822),
title: const Text('መልሕቅ|MELHIK'),
actions: [
TextButton.icon(
onPressed: provider.toggleLanguage,
icon: const Icon(Icons.language, color: Color(0xFFE5B822), size: 18),
label: Text(isAm ? 'EN' : 'አማ', style: const TextStyle(color: Colors.white, fontSize: 12)),
),
if (user.isAdmin)
IconButton(
icon: const Icon(Icons.admin_panel_settings),
tooltip: 'Admin',
onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (BuildContext ctx) => const AdminScreen())),
),
IconButton(
icon: const Icon(Icons.logout),
onPressed: () {
provider.logout();
Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (BuildContext ctx) => const LoginScreen()), (route) => false);
},
),
],
),
body: SingleChildScrollView(
padding: const EdgeInsets.all(14),
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
MemberHeaderBanner(member: user),
const SizedBox(height: 10),
Container(
padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
decoration: BoxDecoration(
color: const Color(0xFF161B22),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: const Color(0xFFE5B822).withValues(alpha: 0.45)),
),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(isAm ? 'የቁጠባ መለያ' : 'Saving Account ID', style: const TextStyle(color: Colors.white54, fontSize: 10.5)),
Text(user.id, style: const TextStyle(color: Color(0xFF3FB950), fontWeight: FontWeight.bold, fontSize: 13)),
],
),
Column(
crossAxisAlignment: CrossAxisAlignment.end,
children: [
Text(isAm ? 'የብድር መለያ' : 'Loan Account ID', style: const TextStyle(color: Colors.white54, fontSize: 10.5)),
Text(user.loanAccountId, style: const TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 13)),
],
),
],
),
),
const SizedBox(height: 14),
Row(
children: [
Expanded(child: _statCard(isAm ? 'ጠቅላላ ቁጠባ' : 'Total Savings', '${FormatUtils.money(user.savings)} ETB', Icons.savings, const Color(0xFF3FB950))),
const SizedBox(width: 10),
Expanded(child: _statCard(isAm ? 'የዕጣ ድርሻ (${user.sharesCount})' : 'Shares (${user.sharesCount})', '${FormatUtils.money(user.shareValue)} ETB', Icons.pie_chart, const Color(0xFFE5B822))),
],
),
const SizedBox(height: 10),
Row(
children: [
Expanded(child: _statCard(isAm ? 'የብድር አቅም (3x)' : 'Loan Capacity (3x)', '${FormatUtils.money(user.loanCapacity3x)} ETB', Icons.account_balance, Colors.tealAccent)),
const SizedBox(width: 10),
Expanded(child: _statCard(isAm ? 'ቀሪ ብድር' : 'Remaining Loan', '${FormatUtils.money(user.remainingLoan)} ETB', Icons.money_off, Colors.orangeAccent)),
],
),
const SizedBox(height: 16),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFF0F6B4B),
foregroundColor: const Color(0xFFE5B822),
side: const BorderSide(color: Color(0xFFE5B822), width: 1.2),
padding: const EdgeInsets.symmetric(vertical: 14),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
),
onPressed: () => _openPaymentDialog(context, user, isAm),
icon: const Icon(Icons.upload_file),
label: Text(
isAm ? 'የቁጠባ / ዕጣ / ብድር መመለሻ ደረሰኝ አስገባ' : 'Submit Saving / Share / Loan Receipt',
style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
),
),
const SizedBox(height: 18),
Text(
isAm ? 'የማኅበሩ አጠቃላይ መረጃ' : 'Society Financial Overview',
style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFE5B822)),
),
const SizedBox(height: 8),
Container(
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: const Color(0xFF161B22),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: Colors.grey.shade800),
),
child: Column(
children: [
_rowItem(isAm ? 'አጠቃላይ የማኅበሩ ቁጠባ:' : 'Total Society Savings:', '${FormatUtils.money(provider.totalSocietySavings)} ETB'),
_rowItem(isAm ? 'አጠቃላይ የማኅበሩ ዕጣ:' : 'Total Society Shares:', '${FormatUtils.money(provider.totalSocietyShares)} ETB'),
_rowItem(isAm ? 'አጠቃላይ ወጪ:' : 'Total Expenses:', '${FormatUtils.money(provider.totalSocietyExpenses)} ETB'),
_rowItem(isAm ? 'ጠቅላላ የተጣራ ካፒታል:' : 'Net Capital:', '${FormatUtils.money(provider.totalSocietyCapital)} ETB'),
],
),
),
],
),
),
);
}
Widget _statCard(String title, String val, IconData icon, Color color) {
return Container(
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: const Color(0xFF161B22),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: Colors.grey.shade800),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Icon(icon, color: color, size: 22),
const SizedBox(height: 6),
Text(title, style: const TextStyle(fontSize: 11, color: Colors.white60)),
const SizedBox(height: 2),
Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
],
),
);
}
Widget _rowItem(String k, String v) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 4),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(k, style: const TextStyle(fontSize: 12.5, color: Colors.white70)),
Text(v, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
],
),
);
}
}

