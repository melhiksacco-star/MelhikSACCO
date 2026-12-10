import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/sacco_models.dart';
import '../services/sacco_provider.dart';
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

  void _openPaymentDialog(BuildContext context, MemberModel user) {
    final dateCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    final grossCtrl = TextEditingController();
    final chargeCtrl = TextEditingController();
    final netCtrl = TextEditingController();
    String selectedType = 'ቁጠባ | Saving';
    String? receiptPath;
    bool scanning = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          Future<void> scanReceipt() async {
            final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 100);
            if (picked == null) return;
            setDlgState(() {
              scanning = true;
              receiptPath = picked.path;
            });

            try {
              final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
              final recognized = await recognizer.processImage(InputImage.fromFilePath(picked.path));
              await recognizer.close();
              final lines = recognized.blocks.expand((b) => b.lines).map((l) => l.text.trim()).toList();
              final text = recognized.text;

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

              List<String> missing = [];
              if (foundDate.isEmpty) missing.add('የተከፈለበት ቀን (Date)');
              if (foundRef.isEmpty) missing.add('የደረሰኝ ቁጥር (Ref No)');
              if (netPaid <= 0) missing.add('የተከፈለ የገንዘብ መጠን (Amount)');

              if (missing.isNotEmpty && ctx.mounted) {
                showDialog(
                  context: ctx,
                  builder: (_) => AlertDialog(
                    title: const Text('ያልተሟላ መረጃ', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    content: Text('ከደረሰኙ ላይ የሚከተሉት መረጃዎች አልተሟሉም፦\n• ${missing.join('\n• ')}\n\nእባክዎ ግልጽ የሆነ የደረሰኝ ስክሪንሾት በማስገባት አሟሉ!'),
                    actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('እሺ'))],
                  ),
                );
              }
            } finally {
              setDlgState(() => scanning = false);
            }
          }

          Widget lockedField(TextEditingController c, String label) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  controller: c,
                  readOnly: true,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    labelText: label,
                    filled: true,
                    fillColor: Colors.grey.shade200,
                    suffixIcon: const Icon(Icons.lock, size: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                ),
              );

          return AlertDialog(
            title: const Text('ክፍያ ማስገቢያ (Receipt OCR)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    items: const [
                      DropdownMenuItem(value: 'ቁጠባ | Saving', child: Text('ቁጠባ | Saving')),
                      DropdownMenuItem(value: 'እጣ | Share', child: Text('እጣ | Share')),
                      DropdownMenuItem(value: 'ብድር መመለሻ | Loan Repay', child: Text('ብድር መመለሻ | Loan Repay')),
                    ],
                    onChanged: (v) => setDlgState(() => selectedType = v!),
                    decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'የክፍያ አይነት'),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: scanning ? null : scanReceipt,
                      icon: const Icon(Icons.receipt_long),
                      label: Text(scanning ? 'በማንበብ ላይ...' : 'የክፍያ ደረሰኝ Screenshot አስገባ'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  lockedField(dateCtrl, 'የተከፈለበት ቀን (Date)'),
                  lockedField(refCtrl, 'የደረሰኝ ቁጥር (Ref No)'),
                  lockedField(grossCtrl, 'ጠቅላላ ክፍያ (Gross ETB)'),
                  lockedField(chargeCtrl, 'የባንክ አገልግሎት ክፍያ (Service Charge)'),
                  lockedField(netCtrl, 'የተጣራ ክፍያ (Net Amount ETB)'),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ሰርዝ')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                onPressed: () {
                  final net = double.tryParse(netCtrl.text) ?? 0.0;
                  if (receiptPath == null || dateCtrl.text.isEmpty || refCtrl.text.isEmpty || net <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('ያልተሟላ መረጃ አለ! እባክዎ ትክክለኛ የደረሰኝ ስክሪንሾት በማስገባት አሟሉ።')),
                    );
                    return;
                  }
                  context.read<SaccoProvider>().submitPayment(PaymentRequestModel(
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
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ክፍያው ለአስተዳዳሪ ማረጋገጫ ተልኳል!')));
                },
                child: const Text('ላክ (Submit)'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final user = provider.currentUser;

    if (user == null) {
      return const LoginScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('መልህቅ SACCO'),
        actions: [
          if (user.isAdmin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              tooltip: 'Admin',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminScreen())),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              provider.logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          MemberHeaderBanner(member: user),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
physics: const NeverScrollableScrollPhysics(),
crossAxisSpacing: 10,
mainAxisSpacing: 10,
childAspectRatio: 1.5,
children: [
_statCard('ጠቅላላ ቁጠባ', '${user.savings.toStringAsFixed(2)} ብር', Icons.savings, Colors.teal),
_statCard('የእጣ ድርሻ (${user.sharesCount})', '${user.shareValue.toStringAsFixed(2)} ብር', Icons.pie_chart, Colors.indigo),
_statCard('የብድር አቅም (3x)', '${user.loanCapacity3x.toStringAsFixed(2)} ብር', Icons.account_balance, Colors.green),
_statCard('ቀሪ ብድር', '${user.remainingLoan.toStringAsFixed(2)} ብር', Icons.money_off, Colors.deepOrange),
],
),
const SizedBox(height: 18),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: Colors.teal,
foregroundColor: Colors.white,
padding: const EdgeInsets.symmetric(vertical: 14),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
),
onPressed: () => _openPaymentDialog(context, user),
icon: const Icon(Icons.upload_file),
label: const Text('የቁጠባ / እጣ / ብድር መመለሻ ደረሰኝ አስገባ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
),
const SizedBox(height: 18),
const Text('የማህበሩ አጠቃላይ መረጃ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
Card(
child: Padding(
padding: const EdgeInsets.all(12),
child: Column(
children: [
_rowItem('አጠቃላይ የማህበሩ ቁጠባ:', '${provider.totalSocietySavings.toStringAsFixed(2)} ብር'),
_rowItem('አጠቃላይ የማህበሩ እጣ:', '${provider.totalSocietyShares.toStringAsFixed(2)} ብር'),
_rowItem('ጠቅላላ ካፒታል:', '${provider.totalSocietyCapital.toStringAsFixed(2)} ብር'),
],
),
),
),
],
),
);
}
Widget _statCard(String title, String val, IconData icon, Color color) {
return Card(
elevation: 2,
child: Padding(
padding: const EdgeInsets.all(10),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(icon, color: color, size: 22),
const SizedBox(height: 6),
Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
],
),
),
);
}
Widget _rowItem(String k, String v) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 4),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [Text(k, style: const TextStyle(fontSize: 13)), Text(v, style: const TextStyle(fontWeight: FontWeight.bold))],
),
);
}
}


