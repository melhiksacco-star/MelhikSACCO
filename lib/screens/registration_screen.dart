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

  final _fanCtrl = TextEditingController();
  final _fNameAm = TextEditingController(), _mNameAm = TextEditingController(), _lNameAm = TextEditingController();
  final _fNameEn = TextEditingController(), _mNameEn = TextEditingController(), _lNameEn = TextEditingController();
  final _dobEt = TextEditingController(), _dobGr = TextEditingController(), _ageCtrl = TextEditingController();
  final _sexAm = TextEditingController(), _sexEn = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityAm = TextEditingController(), _cityEn = TextEditingController();
  final _subCityAm = TextEditingController(), _subCityEn = TextEditingController();
  final _woredaAm = TextEditingController(), _woredaEn = TextEditingController();

  final _bfanCtrl = TextEditingController();
  final _bfNameAm = TextEditingController(), _bmNameAm = TextEditingController(), _blNameAm = TextEditingController();
  final _bfNameEn = TextEditingController(), _bmNameEn = TextEditingController(), _blNameEn = TextEditingController();
  final _bdobEt = TextEditingController(), _bdobGr = TextEditingController(), _bageCtrl = TextEditingController();
  final _bsexAm = TextEditingController(), _bsexEn = TextEditingController();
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

  // እንግሊዝኛውን ስምና አድራሻ ወደ ትክክለኛ የአማርኛ ፊደል መቀየሪያ (ML Kit ግእዝ ካላነበበ)
  String _enToAmharic(String input) {
    if (input.trim().isEmpty) return '';
    final clean = input.trim();
    final upper = clean.toUpperCase();

    const exactMap = {
      'ADDIS ABABA': 'አዲስ አበባ',
      'ADDIS ABEBA': 'አዲስ አበባ',
      'LEMI KURA': 'ለሚ ኩራ',
      'BOLE': 'ቦሌ',
      'YEKA': 'የካ',
      'ARADA': 'አራዳ',
      'KIRKOS': 'ቂርቆስ',
      'LIDETA': 'ልደታ',
      'KOLFE KERANIO': 'ኮልፌ ቀራኒዮ',
      'NIFAS SILK LAFTO': 'ንፋስ ስልክ ላፍቶ',
      'AKAKI KALITI': 'አቃቂ ቃሊቲ',
      'GULLELE': 'ጉለሌ',
      'ADAMA': 'አዳማ',
      'BAHIR DAR': 'ባህር ዳር',
      'HAWASSA': 'ሀዋሳ',
      'DIRE DAWA': 'ድሬ ዳዋ',
      'MEKELLE': 'መቀሌ',
      'GONDAR': 'ጎንደር',
      'JIMMA': 'ጅማ',
      'WOREDA': 'ወረዳ',
    };
    if (exactMap.containsKey(upper)) return exactMap[upper]!;
    if (RegExp(r'^\d+$').hasMatch(clean)) return clean;

    const cons = <String, List<String>>{
      'sh': ['ሸ', 'ሹ', 'ሺ', 'ሻ', 'ሼ', 'ሽ', 'ሾ'],
      'ch': ['ቸ', 'ቹ', 'ቺ', 'ቻ', 'ቼ', 'ች', 'ቾ'],
      'gn': ['ኘ', 'ኙ', 'ኚ', 'ኛ', 'ኜ', 'ኝ', 'ኞ'],
      'ts': ['ጸ', 'ጹ', 'ጺ', 'ጻ', 'ጼ', 'ጽ', 'ጾ'],
      'ph': ['ፈ', 'ፉ', 'ፊ', 'ፋ', 'ፌ', 'ፍ', 'ፎ'],
      'h': ['ሀ', 'ሁ', 'ሂ', 'ሃ', 'ሄ', 'ህ', 'ሆ'],
      'l': ['ለ', 'ሉ', 'ሊ', 'ላ', 'ሌ', 'ል', 'ሎ'],
      'm': ['መ', 'ሙ', 'ሚ', 'ማ', 'ሜ', 'ም', 'ሞ'],
      's': ['ሰ', 'ሱ', 'ሲ', 'ሳ', 'ሴ', 'ስ', 'ሶ'],
      'r': ['ረ', 'ሩ', 'ሪ', 'ራ', 'ሬ', 'ር', 'ሮ'],
      'q': ['ቀ', 'ቁ', 'ቂ', 'ቃ', 'ቄ', 'ቅ', 'ቆ'],
      'k': ['ከ', 'ኩ', 'ኪ', 'ካ', 'ኬ', 'ክ', 'ኮ'],
      'b': ['በ', 'ቡ', 'ቢ', 'ባ', 'ቤ', 'ብ', 'ቦ'],
      'v': ['ቨ', 'ቩ', 'ቪ', 'ቫ', 'ቬ', 'ቭ', 'ቮ'],
      't': ['ተ', 'ቱ', 'ቲ', 'ታ', 'ቴ', 'ት', 'ቶ'],
      'n': ['ነ', 'ኑ', 'ኒ', 'ና', 'ኔ', 'ን', 'ኖ'],
      'w': ['ወ', 'ዉ', 'ዊ', 'ዋ', 'ዌ', 'ው', 'ዎ'],
      'z': ['ዘ', 'ዙ', 'ዚ', 'ዛ', 'ዜ', 'ዝ', 'ዞ'],
      'y': ['የ', 'ዩ', 'ዪ', 'ያ', 'ዬ', 'ይ', 'ዮ'],
      'd': ['ደ', 'ዱ', 'ዲ', 'ዳ', 'ዴ', 'ድ', 'ዶ'],
      'j': ['ጀ', 'ጁ', 'ጂ', 'ጃ', 'ጄ', 'ጅ', 'ጆ'],
      'g': ['ገ', 'ጉ', 'ጊ', 'ጋ', 'ጌ', 'ግ', 'ጎ'],
      'f': ['ፈ', 'ፉ', 'ፊ', 'ፋ', 'ፌ', 'ፍ', 'ፎ'],
      'p': ['ፐ', 'ፑ', 'ፒ', 'ፓ', 'ፔ', 'ፕ', 'ፖ'],
    };
    const vowels = ['e', 'u', 'i', 'a', 'E', 'I', 'o'];

    final s = clean.toLowerCase();
    final sb = StringBuffer();
    int i = 0;
    while (i < s.length) {
      if (s[i] == ' ') {
        sb.write(' ');
        i++;
        continue;
      }
      String? key;
      if (i + 1 < s.length && cons.containsKey(s.substring(i, i + 2))) {
        key = s.substring(i, i + 2);
        i += 2;
      } else if (cons.containsKey(s[i])) {
        key = s[i];
        i += 1;
      }

      if (key != null) {
        int vIdx = 5; // ሳድስ (6ኛ)
        if (i < s.length) {
          final ch = s[i];
          if (ch == 'e') { vIdx = 0; i++; }
          else if (ch == 'u') { vIdx = 1; i++; }
          else if (ch == 'i') { vIdx = 2; i++; }
          else if (ch == 'a') { vIdx = 3; i++; }
          else if (ch == 'o') { vIdx = 6; i++; }
        }
        sb.write(cons[key]![vIdx]);
      } else if (vowels.contains(s[i])) {
        const aVow = {'e': 'አ', 'u': 'ኡ', 'i': 'ኢ', 'a': 'ኣ', 'o': 'ኦ'};
        sb.write(aVow[s[i]] ?? 'አ');
        i++;
      } else {
        sb.write(clean[i]);
        i++;
      }
    }
    return sb.toString();
  }

  Future<String> _autoCropFaydaPhoto(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final srcImage = frame.image;
      final w = srcImage.width.toDouble();
      final h = srcImage.height.toDouble();

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      const targetSize = 400.0;

      canvas.drawImageRect(
        srcImage,
        Rect.fromLTWH(w * 0.04, h * 0.24, w * 0.27, h * 0.56),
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
            if (isMember) _memberPhotoPath = autoCropped;
            else _benPhotoPath = autoCropped;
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
    // 1. FAN ቁጥር (16 አሃዝ)
    final fan = RegExp(r'\b\d{4}\s?\d{4}\s?\d{4}\s?\d{4}\b').firstMatch(text)?.group(0) ?? '';

    // 2. የትውልድ ቀን (DOB) ብቻ (Issue/Expiry date እንዳይወስድ ከDOB መስመር ወይም ከ1940-2015 ያለውን ዓመት ብቻ ይመርጣል)
    String etDob = '';
    String grDob = '';
    final dateRegex = RegExp(r'\b(\d{1,2}[/-]\d{1,2}[/-]\d{4}|\d{4}[/-]\d{1,2}[/-]\d{1,2}|\d{4}/[A-Za-z]{3}/\d{1,2}|\d{1,2}/[A-Za-z]{3}/\d{4})\b');

    for (int i = 0; i < lines.length; i++) {
final up = lines[i].toUpperCase();
if (up.contains('BIRTH') || up.contains('DOB') || lines[i].contains('ትውልድ')) {
final combined = '${lines[i]} ${i + 1 < lines.length ? lines[i + 1] : ''}';
final found = dateRegex.allMatches(combined).map((m) => m.group(0)!).toList();
if (found.isNotEmpty) {
etDob = found[0];
grDob = found.length > 1 ? found[1] : found[0];
break;
}
}
}
if (etDob.isEmpty) {
final allDates = dateRegex.allMatches(text).map((m) => m.group(0)!).toList();
final birthDates = allDates.where((d) {
final ym = RegExp(r'(19\d{2}|20\d{2})').firstMatch(d);
if (ym == null) return false;
final yr = int.parse(ym.group(0)!);
return yr >= 1935 && yr <= (DateTime.now().year - 10);
}).toList();
if (birthDates.isNotEmpty) {
etDob = birthDates[0];
grDob = birthDates.length > 1 ? birthDates[1] : birthDates[0];
}
}
// የግሪጎሪያን ዓመት መለየት (ከሁለቱ ቀናት ትልቁ ዓመት GC ነው)
int y1 = int.tryParse(RegExp(r'(19\d{2}|20\d{2})').firstMatch(etDob)?.group(0) ?? '0') ?? 0;
int y2 = int.tryParse(RegExp(r'(19\d{2}|20\d{2})').firstMatch(grDob)?.group(0) ?? '0') ?? 0;
if (y1 > y2 && y2 > 0) {
final tmp = etDob;
etDob = grDob;
grDob = tmp;
final tmpY = y1;
y1 = y2;
y2 = tmpY;
}
int calcAge = y2 > 1900 ? (DateTime.now().year - y2) : (y1 > 1900 ? (DateTime.now().year - (y1 + 8)) : 0);
// 3. ጾታ
bool isFemale = text.toUpperCase().contains('FEMALE') || text.contains('ሴት');
String sAm = isFemale ? 'ሴት' : 'ወንድ', sEn = isFemale ? 'Female' : 'Male';
// 4. ሙሉ ስም (እንግሊዝኛ እና አማርኛ)
final amNames = lines.where((l) => RegExp(r'^[\u1200-\u137F\s]+$').hasMatch(l) && l.trim().split(RegExp(r'\s+')).length >= 2).toList();
final enNames = lines.where((l) {
final up = l.toUpperCase();
return RegExp(r'^[A-Za-z\s]+$').hasMatch(l) &&
l.trim().split(RegExp(r'\s+')).length >= 2 &&
!up.contains('ETHIOPIA') &&
!up.contains('DIGITAL') &&
!up.contains('FULL NAME') &&
!up.contains('DATE OF') &&
!up.contains('EXPIRY') &&
!up.contains('NATIONAL');
}).toList();
final enP = enNames.isNotEmpty ? enNames.first.trim().split(RegExp(r'\s+')) : [];
final amP = amNames.isNotEmpty
? amNames.first.trim().split(RegExp(r'\s+'))
: enP.map((w) => _enToAmharic(w)).toList();
setState(() {
if (isMember) {
_fanCtrl.text = fan;
_fNameEn.text = enP.isNotEmpty ? enP[0] : '';
_mNameEn.text = enP.length > 1 ? enP[1] : '';
_lNameEn.text = enP.length > 2 ? enP[2] : '';
_fNameAm.text = amP.isNotEmpty ? amP[0] : '';
_mNameAm.text = amP.length > 1 ? amP[1] : '';
_lNameAm.text = amP.length > 2 ? amP[2] : '';
_dobEt.text = etDob;
_dobGr.text = grDob;
_ageCtrl.text = calcAge > 0 ? '$calcAge' : '';
_sexAm.text = sAm;
_sexEn.text = sEn;
} else {
_bfanCtrl.text = fan;
_bfNameEn.text = enP.isNotEmpty ? enP[0] : '';
_bmNameEn.text = enP.length > 1 ? enP[1] : '';
_blNameEn.text = enP.length > 2 ? enP[2] : '';
_bfNameAm.text = amP.isNotEmpty ? amP[0] : '';
_bmNameAm.text = amP.length > 1 ? amP[1] : '';
_blNameAm.text = amP.length > 2 ? amP[2] : '';
_bdobEt.text = etDob;
_bdobGr.text = grDob;
_bageCtrl.text = calcAge > 0 ? '$calcAge' : '';
_bsexAm.text = sAm;
_bsexEn.text = sEn;
}
});
}
void _parseBackFayda(List lines, String text, bool isMember) {
// 1. ስልክ ቁጥር
final phone = RegExp(r'(09\d{8}|+2519\d{8}|07\d{8}|+2517\d{8})').firstMatch(text.replaceAll(' ', ''))?.group(0) ?? '';
// 2. "አድራሻ / Address" ከሚለው ቃል በታች የተዘረዘሩትን 1ኛ ከተማ፣ 2ኛ ክፍለ ከተማ፣ 3ኛ ወረዳ መውሰድ
int addrStartIdx = -1;
for (int i = 0; i < lines.length; i++) {
if (lines[i].toUpperCase().contains('ADDRESS') || lines[i].contains('አድራሻ')) {
addrStartIdx = i + 1;
break;
}
}
final postAddrLines = addrStartIdx != -1 ? lines.sublist(addrStartIdx) : lines;
final enAddr = [];
final amAddr = [];
for (final l in postAddrLines) {
final up = l.toUpperCase();
if (up.contains('FIN') || up.contains('PHONE') || up.contains('NATIONAL') || up.contains('ETHIOPIA') || l.contains('ስልክ')) {
continue;
}
if (RegExp(r'[\u1200-\u137F]').hasMatch(l)) {
amAddr.add(l.trim());
} else if (RegExp(r'[A-Za-z0-9]').hasMatch(l) && !RegExp(r'^(09|07|+251)').hasMatch(l.replaceAll(' ', ''))) {
enAddr.add(l.trim());
}
}
final cEn = enAddr.isNotEmpty ? enAddr[0] : '';
final scEn = enAddr.length > 1 ? enAddr[1] : '';
final wEn = enAddr.length > 2 ? enAddr[2] : '';
final cAm = amAddr.isNotEmpty ? amAddr[0] : _enToAmharic(cEn);
final scAm = amAddr.length > 1 ? amAddr[1] : _enToAmharic(scEn);
final wAm = amAddr.length > 2 ? amAddr[2] : _enToAmharic(wEn);
setState(() {
if (isMember) {
_phoneCtrl.text = phone;
_cityAm.text = cAm;
_cityEn.text = cEn;
_subCityAm.text = scAm;
_subCityEn.text = scEn;
_woredaAm.text = wAm;
_woredaEn.text = wEn;
} else {
_bphoneCtrl.text = phone;
_bcityAm.text = cAm;
_bcityEn.text = cEn;
_bsubCityAm.text = scAm;
_bsubCityEn.text = scEn;
_bworedaAm.text = wAm;
_bworedaEn.text = wEn;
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
required TextEditingController fanCtrl,
required TextEditingController fAm, required TextEditingController mAm, required TextEditingController lAm,
required TextEditingController fEn, required TextEditingController mEn, required TextEditingController lEn,
required TextEditingController dobEt, required TextEditingController dobGr, required TextEditingController ageCtrl,
required TextEditingController sexAm, required TextEditingController sexEn,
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
// 1. FAN ቁጥር ከላይ (መጀመሪያ ላይ)
_lockedBox(fanCtrl, 'የፋይዳ ካርድ ቁጥር / Fayda Card Number (FAN)'),
const SizedBox(height: 8),
// 2. ሙሉ ስም (አማርኛ እና እንግሊዝኛ ጎን ለጎን)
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
const SizedBox(height: 8),
// 3. የትውልድ ቀን (EC እና GC ጎን ለጎን) እና ዕድሜ ከታች
Row(children: [
Expanded(child: _lockedBox(dobEt, 'የትውልድ ቀን (EC)')),
const SizedBox(width: 8),
Expanded(child: _lockedBox(dobGr, 'Date of Birth (GC)')),
]),
const SizedBox(height: 6),
_lockedBox(ageCtrl, 'ዕድሜ / Age (ከትውልድ ቀን የተሰላ)'),
const SizedBox(height: 8),
// 4. ጾታ (አማርኛ እና እንግሊዝኛ ጎን ለጎን)
Row(children: [
Expanded(child: _lockedBox(sexAm, 'ጾታ (አማርኛ)')),
const SizedBox(width: 8),
Expanded(child: _lockedBox(sexEn, 'Sex (English)')),
]),
const SizedBox(height: 8),
// 5. ከጀርባ: ስልክ እና አድራሻ (1ኛ ከተማ፣ 2ኛ ክፍለ ከተማ፣ 3ኛ ወረዳ)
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
fanCtrl: _fanCtrl,
fAm: _fNameAm, mAm: _mNameAm, lAm: _lNameAm, fEn: _fNameEn, mEn: _mNameEn, lEn: _lNameEn,
dobEt: _dobEt, dobGr: _dobGr, ageCtrl: _ageCtrl, sexAm: _sexAm, sexEn: _sexEn,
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
fanCtrl: _bfanCtrl,
fAm: _bfNameAm, mAm: _bmNameAm, lAm: _blNameAm, fEn: _bfNameEn, mEn: _bmNameEn, lEn: _blNameEn,
dobEt: _bdobEt, dobGr: _bdobGr, ageCtrl: _bageCtrl, sexAm: _bsexAm, sexEn: _bsexEn,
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

