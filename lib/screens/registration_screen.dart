import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../models/sacco_models.dart';
import '../services/sacco_provider.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});
  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _fNameAm = TextEditingController(), _mNameAm = TextEditingController(), _lNameAm = TextEditingController();
  final _fNameEn = TextEditingController(), _mNameEn = TextEditingController(), _lNameEn = TextEditingController();
  final _dobEt = TextEditingController(), _dobGr = TextEditingController(), _ageCtrl = TextEditingController();
  final _sexAm = TextEditingController(), _sexEn = TextEditingController(), _fanCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityAm = TextEditingController(), _cityEn = TextEditingController();
  final _subCityAm = TextEditingController(), _subCityEn = TextEditingController();
  final _woredaAm = TextEditingController(), _woredaEn = TextEditingController();

  final _bfNameAm = TextEditingController(), _bmNameAm = TextEditingController(), _blNameAm = TextEditingController();
  final _bfNameEn = TextEditingController(), _bmNameEn = TextEditingController(), _blNameEn = TextEditingController();
  final _bdobEt = TextEditingController(), _bdobGr = TextEditingController(), _bageCtrl = TextEditingController();
  final _bsexAm = TextEditingController(), _bsexEn = TextEditingController(), _bfanCtrl = TextEditingController();
  final _bphoneCtrl = TextEditingController();
  final _bcityAm = TextEditingController(), _bcityEn = TextEditingController();
  final _bsubCityAm = TextEditingController(), _bsubCityEn = TextEditingController();
  final _bworedaAm = TextEditingController(), _bworedaEn = TextEditingController();

  final _payDateCtrl = TextEditingController();
  final _receiptNoCtrl = TextEditingController();
  final _grossAmountCtrl = TextEditingController();
  final _serviceChargeCtrl = TextEditingController();
  final _netAmountCtrl = TextEditingController();

  final _pinCtrl = TextEditingController();
  String? _memberPhotoPath, _benPhotoPath, _receiptImagePath;
  String? _selectedOccupation, _selectedRelation;
  final String _selectedPayType = 'መመዝገቢያ እና ቁጠባ | Registration & Saving';
  bool _isScanning = false;

  final List<String> _occupations = [
    'የመንግስት ሰራተኛ | Government Employee',
    'የግል ድርጅት ሰራተኛ | Private Org Employee',
    'የግል ሥራ | Self-Employed',
  ];

  final List<String> _relationships = [
    'አባት | Father', 'እናት | Mother', 'አያት (ወንድ) | Grandfather', 'አያት (ሴት) | Grandmother',
    'ልጅ (ወንድ) | Son', 'ልጅ (ሴት) | Daughter', 'የልጅ ልጅ | Grandchild',
    'ባለቤት | Spouse', 'ወንድም | Brother', 'እህት | Sister',
    'አጎት | Uncle', 'አክስት | Aunt', 'የወንድም/የእህት ልጅ | Nephew/Niece',
  ];

  void _showAlert(String msg) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: const Text('ማሳሰቢያ / Notice', style: TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold)),
        content: Text(msg, style: const TextStyle(color: Colors.white)),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('እሺ / OK', style: TextStyle(color: Color(0xFFE5B822))))],
      ),
    );
  }

  // ሲስተሙ ራሱ ከፋይዳ ፊት ለፊት ምስል ላይ ጉርድ ፎቶውን በራስ-ሰር (Automatically) በ400x400 ይቆርጣል
  Future<String> _autoCropFaydaPhoto(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final srcImage = frame.image;

      final w = srcImage.width.toDouble();
      final h = srcImage.height.toDouble();

      // የፋይዳ ካርድ ጉርድ ፎቶ የሚገኝበት መደበኛ ቦታ (በግራ በኩል ከላይ ወደ ታች)
      final cropLeft = w * 0.04;
      final cropTop = h * 0.24;
      final cropWidth = w * 0.27;
      final cropHeight = h * 0.56;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      const targetSize = 400.0;

      canvas.drawImageRect(
        srcImage,
        Rect.fromLTWH(cropLeft, cropTop, cropWidth, cropHeight),
        const Rect.fromLTWH(0, 0, targetSize, targetSize),
        Paint()..filterQuality = FilterQuality.high,
      );

      final picture = recorder.endRecording();
      final croppedImg = await picture.toImage(targetSize.toInt(), targetSize.toInt());
      final byteData = await croppedImg.toByteData(format: ui.ImageByteFormat.png);

      if (byteData != null) {
        final dir = await getApplicationDocumentsDirectory();
        final outPath = '${dir.path}/fayda_auto_${DateTime.now().millisecondsSinceEpoch}.png';
        await File(outPath).writeAsBytes(byteData.buffer.asUint8List());
        return outPath;
      }
    } catch (_) {}
    return imagePath;
  }

  Future<void> _scanFaydaCard({required bool isMember, required bool isFront}) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 100);
    if (picked == null) return;
    setState(() => _isScanning = true);
    try {
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final recognized = await recognizer.processImage(InputImage.fromFilePath(picked.path));
      await recognizer.close();
      final lines = recognized.blocks.expand((b) => b.lines).map((l) => l.text.trim()).toList();
      final fullText = recognized.text;

      if (isFront) {
        _parseFrontFayda(lines, fullText, isMember);
        final autoCropped = await _autoCropFaydaPhoto(picked.path);
        if (mounted) {
          setState(() {
            if (isMember) {
              _memberPhotoPath = autoCropped;
            } else {
              _benPhotoPath = autoCropped;
            }
          });
        }
      } else {
        _parseBackFayda(lines, fullText, isMember);
      }
    } catch (e) {
      _showAlert('የፋይዳ ንባብ ስህተት: $e');
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  void _parseFrontFayda(List<String> lines, String text, bool isMember) {
    final fan = RegExp(r'\b\d{4}\s?\d{4}\s?\d{4}\s?\d{4}\b').firstMatch(text)?.group(0) ?? '';
    final dates = RegExp(r'\b(\d{2}[/-]\d{2}[/-]\d{4}|\d{4}[/-]\d{2}[/-]\d{2})\b').allMatches(text).map((m) => m.group(0)!).toList();
    String etDob = dates.isNotEmpty ? dates.first : '';
    String grDob = dates.length > 1 ? dates[1] : etDob;
    final yearMatch = RegExp(r'(19\d{2}|20\d{2})').firstMatch(grDob);
    int calcAge = yearMatch != null ? (DateTime.now().year - int.parse(yearMatch.group(0)!)) : 0;

    bool isFemale = text.toUpperCase().contains('FEMALE') || text.contains('ሴት');
    String sAm = isFemale ? 'ሴት' : 'ወንድ', sEn = isFemale ? 'Female' : 'Male';

    final amNames = lines.where((l) => RegExp(r'^[\u1200-\u137F\s]+$').hasMatch(l) && l.split(' ').length >= 2).toList();
    final enNames = lines.where((l) => RegExp(r'^[A-Za-z\s]+$').hasMatch(l) && l.split(' ').length >= 2 && !l.toUpperCase().contains('ETHIOPIA')).toList();
    final amP = amNames.isNotEmpty ? amNames.first.split(RegExp(r'\s+')) : <String>[];
    final enP = enNames.isNotEmpty ? enNames.first.split(RegExp(r'\s+')) : <String>[];

    setState(() {
      if (isMember) {
        _fNameAm.text = amP.isNotEmpty ? amP[0] : ''; _mNameAm.text = amP.length > 1 ? amP[1] : ''; _lNameAm.text = amP.length > 2 ? amP[2] : '';
        _fNameEn.text = enP.isNotEmpty ? enP[0] : ''; _mNameEn.text = enP.length > 1 ? enP[1] : ''; _lNameEn.text = enP.length > 2 ? enP[2] : '';
        _dobEt.text = etDob; _dobGr.text = grDob; _ageCtrl.text = calcAge > 0 ? '$calcAge' : '';
        _sexAm.text = sAm; _sexEn.text = sEn; _fanCtrl.text = fan;
      } else {
        _bfNameAm.text = amP.isNotEmpty ? amP[0] : ''; _bmNameAm.text = amP.length > 1 ? amP[1] : ''; _blNameAm.text = amP.length > 2 ? amP[2] : '';
        _bfNameEn.text = enP.isNotEmpty ? enP[0] : ''; _bmNameEn.text = enP.length > 1 ? enP[1] : ''; _blNameEn.text = enP.length > 2 ? enP[2] : '';
        _bdobEt.text = etDob; _bdobGr.text = grDob; _bageCtrl.text = calcAge > 0 ? '$calcAge' : '';
        _bsexAm.text = sAm; _bsexEn.text = sEn; _bfanCtrl.text = fan;
      }
    });
  }

  void _parseBackFayda(List<String> lines, String text, bool isMember) {
    final phone = RegExp(r'(09\d{8}|\+2519\d{8}|07\d{8}|\+2517\d{8})').firstMatch(text.replaceAll(' ', ''))?.group(0) ?? '';
    final amAddr = lines.where((l) => RegExp(r'[\u1200-\u137F]').hasMatch(l) && !l.contains('ስልክ') && !l.contains('አድራሻ')).toList();
    final enAddr = lines.where((l) => RegExp(r'[A-Za-z]').hasMatch(l) && !l.toUpperCase().contains('PHONE') && !l.toUpperCase().contains('ADDRESS')).toList();

    setState(() {
      if (isMember) {
        _phoneCtrl.text = phone;
        _cityAm.text = amAddr.isNotEmpty ? amAddr[0] : ''; _subCityAm.text = amAddr.length > 1 ? amAddr[1] : ''; _woredaAm.text = amAddr.length > 2 ? amAddr[2] : '';
        _cityEn.text = enAddr.isNotEmpty ? enAddr[0] : ''; _subCityEn.text = enAddr.length > 1 ? enAddr[1] : ''; _woredaEn.text = enAddr.length > 2 ? enAddr[2] : '';
      } else {
        _bphoneCtrl.text = phone;
        _bcityAm.text = amAddr.isNotEmpty ? amAddr[0] : ''; _bsubCityAm.text = amAddr.length > 1 ? amAddr[1] : ''; _bworedaAm.text = amAddr.length > 2 ? amAddr[2] : '';
        _bcityEn.text = enAddr.isNotEmpty ? enAddr[0] : ''; _bsubCityEn.text = enAddr.length > 1 ? enAddr[1] : ''; _bworedaEn.text = enAddr.length > 2 ? enAddr[2] : '';
}
});
}
Future _scanPaymentReceipt() async {
final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 100);
if (picked == null) return;
setState(() {
_isScanning = true;
_receiptImagePath = picked.path;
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
final amtMatch = RegExp(r'(\d{1,3}(?:,\d{3})*(?:.\d{1,2})?|\d+.\d{2})').firstMatch(line);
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
setState(() {
_payDateCtrl.text = foundDate;
_receiptNoCtrl.text = foundRef;
_grossAmountCtrl.text = totalPaid > 0 ? totalPaid.toStringAsFixed(2) : '';
_serviceChargeCtrl.text = serviceCharge.toStringAsFixed(2);
_netAmountCtrl.text = netPaid > 0 ? netPaid.toStringAsFixed(2) : '';
});
final List missing = [];
if (foundDate.isEmpty) missing.add('የተከፈለበት ቀን (Payment Date)');
if (foundRef.isEmpty) missing.add('የደረሰኝ ቁጥር (Receipt/Ref No)');
if (netPaid <= 0) missing.add('የተከፈለ የገንዘብ መጠን (Amount)');
if (missing.isNotEmpty) {
_showAlert('ከደረሰኙ ላይ የሚከተሉት መረጃዎች አልተሟሉም፦\n• ${missing.join('\n• ')}\n\nእባክዎ ግልጽ የሆነ የደረሰኝ ስክሪንሾት በማስገባት ያሟሉ!');
}
} catch (e) {
_showAlert('ደረሰኙን ማንበብ አልተቻለም: $e');
} finally {
if (mounted) setState(() => _isScanning = false);
}
}
Widget _lockedBox(TextEditingController ctrl, String label) {
return TextFormField(
controller: ctrl,
readOnly: true,
style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
decoration: InputDecoration(
labelText: label,
labelStyle: const TextStyle(fontSize: 11, color: Colors.white70),
filled: true,
fillColor: const Color(0xFF0D1117),
suffixIcon: const Icon(Icons.lock, size: 13, color: Color(0xFFE5B822)),
contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
enabledBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(8),
borderSide: BorderSide(color: Colors.grey.shade800),
),
border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
),
validator: (v) => (v == null || v.trim().isEmpty) ? 'እባክዎ ያሟሉ' : null,
);
}
Widget _buildFaydaSection({
required String title, required bool isMember, required String? photoPath,
required TextEditingController fAm, required TextEditingController mAm, required TextEditingController lAm,
required TextEditingController fEn, required TextEditingController mEn, required TextEditingController lEn,
required TextEditingController dobEt, required TextEditingController dobGr, required TextEditingController ageCtrl,
required TextEditingController sexAm, required TextEditingController sexEn, required TextEditingController fanCtrl,
required TextEditingController phoneCtrl,
required TextEditingController cityAm, required TextEditingController cityEn,
required TextEditingController subCityAm, required TextEditingController subCityEn,
required TextEditingController woredaAm, required TextEditingController woredaEn,
}) {
return Container(
margin: const EdgeInsets.only(bottom: 16),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: const Color(0xFF161B22),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: Colors.grey.shade800),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFE5B822))),
const SizedBox(height: 10),
Row(children: [
Expanded(
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
onPressed: () => _scanFaydaCard(isMember: isMember, isFront: true),
icon: const Icon(Icons.credit_card, size: 17),
label: const Text('1. ፋይዳ ፊት (Front)', style: TextStyle(fontSize: 12)),
),
),
const SizedBox(width: 8),
Expanded(
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
onPressed: () => _scanFaydaCard(isMember: isMember, isFront: false),
icon: const Icon(Icons.qr_code, size: 17),
label: const Text('2. ፋይዳ ጀርባ (Back)', style: TextStyle(fontSize: 12)),
),
),
]),
const SizedBox(height: 12),
Center(
child: Container(
width: 95, height: 95,
decoration: BoxDecoration(
color: const Color(0xFF0D1117),
border: Border.all(color: const Color(0xFFE5B822), width: 1.5),
borderRadius: BorderRadius.circular(10),
),
child: photoPath != null
? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(photoPath), fit: BoxFit.cover))
: const Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(Icons.person, size: 36, color: Color(0xFFE5B822)),
Text('ጉርድ ፎቶ (Auto)', style: TextStyle(fontSize: 10, color: Colors.white70)),
],
),
),
),
const SizedBox(height: 12),
// አማርኛ እና እንግሊዝኛ ጎን ለጎን (Side-by-Side)
Row(children: [
Expanded(child: _lockedBox(fAm, 'ስም (አማርኛ)')),
const SizedBox(width: 8),
Expanded(child: _lockedBox(fEn, 'First Name (EN)')),
]),
const SizedBox(height: 6),
Row(children: [
Expanded(child: _lockedBox(mAm, 'የአባት ስም (አማርኛ)')),
const SizedBox(width: 8),
Expanded(child: _lockedBox(mEn, 'Father Name (EN)')),
]),
const SizedBox(height: 6),
Row(children: [
Expanded(child: _lockedBox(lAm, 'የአያት ስም (አማርኛ)')),
const SizedBox(width: 8),
Expanded(child: _lockedBox(lEn, 'Grandfather (EN)')),
]),
const SizedBox(height: 6),
Row(children: [
Expanded(flex: 3, child: _lockedBox(dobEt, 'የትውልድ ቀን (EC)')),
const SizedBox(width: 6),
Expanded(flex: 3, child: _lockedBox(dobGr, 'DOB (GC)')),
const SizedBox(width: 6),
Expanded(flex: 2, child: _lockedBox(ageCtrl, 'ዕድሜ')),
]),
const SizedBox(height: 6),
Row(children: [
Expanded(flex: 2, child: _lockedBox(sexAm, 'ጾታ')),
const SizedBox(width: 6),
Expanded(flex: 2, child: _lockedBox(sexEn, 'Sex')),
const SizedBox(width: 6),
Expanded(flex: 4, child: _lockedBox(fanCtrl, 'FAN Number')),
]),
const SizedBox(height: 6),
_lockedBox(phoneCtrl, 'ስልክ ቁጥር / Phone Number'),
const SizedBox(height: 6),
Row(children: [
Expanded(child: _lockedBox(cityAm, 'ከተማ (አማርኛ)')),
const SizedBox(width: 8),
Expanded(child: _lockedBox(cityEn, 'City (EN)')),
]),
const SizedBox(height: 6),
Row(children: [
Expanded(child: _lockedBox(subCityAm, 'ክፍለ ከተማ (አማርኛ)')),
const SizedBox(width: 8),
Expanded(child: _lockedBox(subCityEn, 'Sub-City (EN)')),
]),
const SizedBox(height: 6),
Row(children: [
Expanded(child: _lockedBox(woredaAm, 'ወረዳ (አማርኛ)')),
const SizedBox(width: 8),
Expanded(child: _lockedBox(woredaEn, 'Woreda (EN)')),
]),
],
),
);
}
void _submitRegistration() {
if (!_formKey.currentState!.validate()) {
_showAlert('ያልተሟሉ መረጃዎች አሉ። እባክዎ ሁሉንም ሳጥኖች አሟሉ!');
return;
}
if (_memberPhotoPath == null || _benPhotoPath == null || _receiptImagePath == null) {
_showAlert('እባክዎ የአባል ፋይዳ፣ የወራሽ ፋይዳ እና የክፍያ ደረሰኝ ስክሪንሾት መግባታቸውን ያረጋግጡ!');
return;
}
final provider = Provider.of(context, listen: false);
final newId = 'MS-${(provider.members.length + 1).toString().padLeft(4, '0')}';
final fullName = '${_fNameAm.text} ${_mNameAm.text} ${_lNameAm.text}'.trim();
final member = MemberModel(
id: newId,
firstNameAm: _fNameAm.text, fatherNameAm: _mNameAm.text, grandFatherNameAm: _lNameAm.text,
firstNameEn: _fNameEn.text, fatherNameEn: _mNameEn.text, grandFatherNameEn: _lNameEn.text,
dobEthiopian: _dobEt.text, dobGregorian: _dobGr.text, age: int.tryParse(_ageCtrl.text) ?? 18,
genderAm: _sexAm.text, genderEn: _sexEn.text, faydaFan: _fanCtrl.text, photoPath: _memberPhotoPath,
phone: _phoneCtrl.text, cityAm: _cityAm.text, cityEn: _cityEn.text,
subCityAm: _subCityAm.text, subCityEn: _subCityEn.text, woredaAm: _woredaAm.text, woredaEn: _woredaEn.text,
occupation: _selectedOccupation!,
pin: _pinCtrl.text.trim(),
isApproved: false,
benFirstNameAm: _bfNameAm.text, benFatherNameAm: _bmNameAm.text, benGrandFatherNameAm: _blNameAm.text,
benFirstNameEn: _bfNameEn.text, benFatherNameEn: _bmNameEn.text, benGrandFatherNameEn: _blNameEn.text,
benDobEthiopian: _bdobEt.text, benDobGregorian: _bdobGr.text, benAge: int.tryParse(_bageCtrl.text) ?? 18,
benGenderAm: _bsexAm.text, benGenderEn: _bsexEn.text, benFaydaFan: _bfanCtrl.text, benPhotoPath: _benPhotoPath,
benPhone: _bphoneCtrl.text, benCityAm: _bcityAm.text, benCityEn: _bcityEn.text,
benSubCityAm: _bsubCityAm.text, benSubCityEn: _bsubCityEn.text, benWoredaAm: _bworedaAm.text, benWoredaEn: _bworedaEn.text,
benRelationship: _selectedRelation!,
);
final payment = PaymentRequestModel(
id: 'PAY-${DateTime.now().millisecondsSinceEpoch}',
memberId: newId,
memberName: fullName,
type: _selectedPayType,
amount: double.tryParse(_grossAmountCtrl.text) ?? 0.0,
bankServiceCharge: double.tryParse(_serviceChargeCtrl.text) ?? 0.0,
netAmount: double.tryParse(_netAmountCtrl.text) ?? 0.0,
receiptNo: _receiptNoCtrl.text,
paymentDate: _payDateCtrl.text,
receiptImagePath: _receiptImagePath,
isApproved: false,
);
provider.registerMember(member);
provider.submitPayment(payment);
Navigator.pop(context);
ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ምዝገባ እና ክፍያ ተልኳል! መለያዎ: $newId')));
}
@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFF0D1117),
appBar: AppBar(
backgroundColor: const Color(0xFF161B22),
foregroundColor: const Color(0xFFE5B822),
title: const Text('የአዲስ አባል ምዝገባ (Sign Up)'),
),
body: _isScanning
? const Center(child: CircularProgressIndicator(color: Color(0xFFE5B822)))
: Form(
key: _formKey,
child: ListView(
padding: const EdgeInsets.all(12),
children: [
_buildFaydaSection(
title: 'ሀ. የአባል መረጃ (ከፋይዳ ካርድ)', isMember: true, photoPath: _memberPhotoPath,
fAm: _fNameAm, mAm: _mNameAm, lAm: _lNameAm, fEn: _fNameEn, mEn: _mNameEn, lEn: _lNameEn,
dobEt: _dobEt, dobGr: _dobGr, ageCtrl: _ageCtrl, sexAm: _sexAm, sexEn: _sexEn, fanCtrl: _fanCtrl,
phoneCtrl: _phoneCtrl, cityAm: _cityAm, cityEn: _cityEn, subCityAm: _subCityAm, subCityEn: _subCityEn, woredaAm: _woredaAm, woredaEn: _woredaEn,
),
Container(
margin: const EdgeInsets.only(bottom: 16),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: const Color(0xFF161B22),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: Colors.grey.shade800),
),
child: Column(
children: [
DropdownButtonFormField(
dropdownColor: const Color(0xFF161B22),
style: const TextStyle(color: Colors.white, fontSize: 13),
value: _selectedOccupation,
hint: const Text('ምረጡ... (የሥራ ዘርፍ)', style: TextStyle(color: Colors.white70)),
items: _occupations.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
onChanged: (v) => setState(() => _selectedOccupation = v),
validator: (v) => v == null ? 'እባክዎ የሥራ ዘርፍ ይምረጡ' : null,
decoration: const InputDecoration(
border: OutlineInputBorder(),
labelText: 'የሥራ ዘርፍ / Occupation',
labelStyle: TextStyle(color: Color(0xFFE5B822)),
),
),
const SizedBox(height: 10),
TextFormField(
controller: _pinCtrl,
obscureText: true,
keyboardType: TextInputType.number,
maxLength: 4,
style: const TextStyle(color: Colors.white),
decoration: const InputDecoration(
border: OutlineInputBorder(),
labelText: 'የይለፍ ቃል (4 አሃዝ PIN)',
labelStyle: TextStyle(color: Color(0xFFE5B822)),
),
validator: (v) => (v == null || v.length != 4) ? '4 አሃዝ PIN ያስገቡ' : null,
),
],
),
),
_buildFaydaSection(
title: 'ለ. የወራሽ መረጃ (ከወራሽ ፋይዳ ካርድ)', isMember: false, photoPath: _benPhotoPath,
fAm: _bfNameAm, mAm: _bmNameAm, lAm: _blNameAm, fEn: _bfNameEn, mEn: _bmNameEn, lEn: _blNameEn,
dobEt: _bdobEt, dobGr: _bdobGr, ageCtrl: _bageCtrl, sexAm: _bsexAm, sexEn: _bsexEn, fanCtrl: _bfanCtrl,
phoneCtrl: _bphoneCtrl, cityAm: _bcityAm, cityEn: _bcityEn, subCityAm: _bsubCityAm, subCityEn: _bsubCityEn, woredaAm: _bworedaAm, woredaEn: _bworedaEn,
),
Container(
margin: const EdgeInsets.only(bottom: 16),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: const Color(0xFF161B22),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: Colors.grey.shade800),
),
child: DropdownButtonFormField(
dropdownColor: const Color(0xFF161B22),
style: const TextStyle(color: Colors.white, fontSize: 13),
value: _selectedRelation,
hint: const Text('የወራሽ ዝምድና አይነት ምረጡ...', style: TextStyle(color: Colors.white70)),
items: _relationships.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
onChanged: (v) => setState(() => _selectedRelation = v),
validator: (v) => v == null ? 'እባክዎ የዝምድና አይነት ይምረጡ' : null,
decoration: const InputDecoration(
border: OutlineInputBorder(),
labelText: 'የዝምድና አይነት / Relationship',
labelStyle: TextStyle(color: Color(0xFFE5B822)),
),
),
),
Container(
margin: const EdgeInsets.only(bottom: 20),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: const Color(0xFF161B22),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: Colors.grey.shade800),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text('ሐ. የክፍያ ደረሰኝ (Payment Receipt Screenshot)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFE5B822))),
const SizedBox(height: 10),
SizedBox(
width: double.infinity,
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
onPressed: _scanPaymentReceipt,
icon: const Icon(Icons.receipt_long),
label: const Text('የክፍያ ደረሰኝ Screenshot አስገባ'),
),
),
const SizedBox(height: 10),
Row(children: [
Expanded(child: _lockedBox(_payDateCtrl, 'የተከፈለበት ቀን (Date)')),
const SizedBox(width: 6),
Expanded(child: _lockedBox(_receiptNoCtrl, 'የደረሰኝ ቁጥር (Ref No)')),
]),
const SizedBox(height: 8),
Row(children: [
Expanded(child: _lockedBox(_grossAmountCtrl, 'ጠቅላላ ክፍያ (Gross)')),
const SizedBox(width: 6),
Expanded(child: _lockedBox(_serviceChargeCtrl, 'የባንክ ክፍያ (Fee)')),
const SizedBox(width: 6),
Expanded(child: _lockedBox(_netAmountCtrl, 'የተጣራ ክፍያ (Net)')),
]),
],
),
),
ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFF0F6B4B),
foregroundColor: const Color(0xFFE5B822),
side: const BorderSide(color: Color(0xFFE5B822), width: 1.2),
padding: const EdgeInsets.symmetric(vertical: 14),
),
onPressed: _submitRegistration,
child: const Text('ምዝገባውንና ክፍያውን አጠናቅቅ (Submit)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
),
],
),
),
);
}
}

