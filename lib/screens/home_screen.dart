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
