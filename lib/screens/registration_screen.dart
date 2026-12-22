import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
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
  String? _memberPhotoPath, _memberFrontPath, _memberBackPath;
  String? _benPhotoPath, _benFrontPath, _benBackPath;
  String? _receiptFilePath, _receiptFileName;
  String? _selectedOccupation;
  String? _selectedRelation;
  final String _selectedPayType = 'መመዝገቢያ እና ቁጠባ | Registration & Saving';
  bool _isScanning = false;

  static const List<String> _occupations = [
    'የመንግስት ሰራተኛ | Government Employee',
    'የግል ድርጅት ሰራተኛ | Private Org Employee',
    'የግል ሥራ | Self-Employed',
  ];

  static const List<String> _relationships = [
    'አባት | Father',
    'እናት | Mother',
    'አያት (ወንድ) | Grandfather',
    'አያት (ሴት) | Grandmother',
    'ልጅ (ወንድ) | Son',
    'ልጅ (ሴት) | Daughter',
    'የልጅ ልጅ | Grandchild',
    'ባለቤት | Spouse',
    'ወንድም | Brother',
    'እህት | Sister',
    'አጎት | Uncle',
    'አክስት | Aunt',
    'የወንድም/የእህት ልጅ | Nephew/Niece',
  ];

  String _to9Digits(String raw) {
    final d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.length >= 9) return d.substring(d.length - 9);
    return d;
  }

  void _showAlert(String msg) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: const Text('ማሳሰቢያ / Notice', style: TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold)),
        content: Text(msg, style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('እሺ / OK', style: TextStyle(color: Color(0xFFE5B822))),
          ),
        ],
      ),
    );
  }

  void _previewImage(String title, String path) {
    if (path.toLowerCase().endsWith('.pdf')) {
      _showAlert('የተጫነ PDF ደረሰኝ ፋይል:\n${path.split('/').last}');
      return;
    }
    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: Text(title, style: const TextStyle(color: Color(0xFFE5B822), fontSize: 15, fontWeight: FontWeight.bold)),
        content: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(path), fit: BoxFit.contain)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ዝጋ / Close', style: TextStyle(color: Color(0xFFE5B822))),
          ),
        ],
      ),
    );
  }

  void _clearFaydaData({required bool isMember, required bool isFront}) {
    setState(() {
      if (isMember) {
        if (isFront) {
          _memberFrontPath = null;
          _memberPhotoPath = null;
          _fanCtrl.clear();
          _fNameAm.clear();
          _mNameAm.clear();
          _lNameAm.clear();
          _fNameEn.clear();
          _mNameEn.clear();
          _lNameEn.clear();
          _dobEt.clear();
          _dobGr.clear();
          _ageCtrl.clear();
          _sexAm.clear();
          _sexEn.clear();
        } else {
          _memberBackPath = null;
          _phoneCtrl.clear();
          _cityAm.clear();
          _cityEn.clear();
          _subCityAm.clear();
          _subCityEn.clear();
          _woredaAm.clear();
          _woredaEn.clear();
        }
      } else {
        if (isFront) {
          _benFrontPath = null;
          _benPhotoPath = null;
          _bfanCtrl.clear();
          _bfNameAm.clear();
          _bmNameAm.clear();
          _blNameAm.clear();
          _bfNameEn.clear();
          _bmNameEn.clear();
          _blNameEn.clear();
          _bdobEt.clear();
          _bdobGr.clear();
          _bageCtrl.clear();
          _bsexAm.clear();
          _bsexEn.clear();
        } else {
          _benBackPath = null;
          _bphoneCtrl.clear();
          _bcityAm.clear();
          _bcityEn.clear();
          _bsubCityAm.clear();
          _bsubCityEn.clear();
          _bworedaAm.clear();
          _bworedaEn.clear();
        }
      }
    });
  }

  String _enToAmharic(String input) {
    if (input.trim().isEmpty) return '';
    final clean = input.trim();
    final upper = clean.toUpperCase();
    const exactMap = <String, String>{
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
    const vowels = <String>['e', 'u', 'i', 'a', 'E', 'I', 'o'];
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
        int vIdx = 5;
        if (i < s.length) {
          final ch = s[i];
          if (ch == 'e') {
            vIdx = 0;
            i++;
          } else if (ch == 'u') {
            vIdx = 1;
            i++;
          } else if (ch == 'i') {
            vIdx = 2;
            i++;
          } else if (ch == 'a') {
            vIdx = 3;
            i++;
          } else if (ch == 'o') {
            vIdx = 6;
            i++;
          }
        }
        sb.write(cons[key]![vIdx]);
      } else if (vowels.contains(s[i])) {
        const aVow = <String, String>{'e': 'አ', 'u': 'ኡ', 'i': 'ኢ', 'a': 'ኣ', 'o': 'ኦ'};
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
final croppedImg = await recorder.endRecording().toImage(targetSize.toInt(), targetSize.toInt());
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
Future _scanFaydaCard({required bool isMember, required bool isFront}) async {
final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 100);
if (picked == null) return;
setState(() => _isScanning = true);
try {
final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
final recognized = await recognizer.processImage(InputImage.fromFilePath(picked.path));
await recognizer.close();
final List lines = recognized.blocks.expand((b) => b.lines).map((l) => l.text.trim()).toList();
final fullText = recognized.text;
if (isFront) {
final ok = _parseFrontFayda(lines, fullText, isMember);
if (!ok) {
_showAlert('ያስገቡት ምስል ትክክለኛ የፋይዳ ፊት ለፊት (Front) ካርድ አይደለም! እባክዎ ትክክለኛውን የፋይዳ ፊት ካርድ ያስገቡ።');
return;
}
final autoCropped = await _autoCropFaydaPhoto(picked.path);
if (mounted) {
setState(() {
if (isMember) {
_memberFrontPath = picked.path;
_memberPhotoPath = autoCropped;
} else {
_benFrontPath = picked.path;
_benPhotoPath = autoCropped;
}
});
}
} else {
final ok = _parseBackFayda(lines, fullText, isMember);
if (!ok) {
_showAlert('ያስገቡት ምስል ትክክለኛ የፋይዳ ጀርባ (Back) ካርድ አይደለም! እባክዎ ስልክ ቁጥርና አድራሻ የያዘውን የፋይዳ ጀርባ ካርድ ያስገቡ።');
return;
}
if (mounted) {
setState(() {
if (isMember) {
_memberBackPath = picked.path;
} else {
_benBackPath = picked.path;
}
});
}
}
} catch (e) {
_showAlert('የፋይዳ ንባብ ስህተት: $e');
} finally {
if (mounted) setState(() => _isScanning = false);
}
}
bool _parseFrontFayda(List lines, String text, bool isMember) {
final upperText = text.toUpperCase();
String fan = '';
final fanGrouped = RegExp(r'\b\d{4}[\s-]?\d{4}[\s-]?\d{4}[\s-]?\d{4}\b').firstMatch(text);
if (fanGrouped != null) {
final digits = fanGrouped.group(0)!.replaceAll(RegExp(r'\D'), '');
if (digits.length == 16) {
fan = '${digits.substring(0, 4)} ${digits.substring(4, 8)} ${digits.substring(8, 12)} ${digits.substring(12, 16)}';
}
}
if (fan.isEmpty) {
for (final l in lines) {
final digitsOnly = l.replaceAll(RegExp(r'\D'), '');
if (digitsOnly.length == 16) {
fan = '${digitsOnly.substring(0, 4)} ${digitsOnly.substring(4, 8)} ${digitsOnly.substring(8, 12)} ${digitsOnly.substring(12, 16)}';
break;
}
}
}
String etDob = '', grDob = '';
final dateRegex = RegExp(r'\b(\d{1,2}[/-]\d{1,2}[/-]\d{4}|\d{4}[/-]\d{1,2}[/-]\d{1,2}|\d{4}/[A-Za-z]{3}/\d{1,2}|\d{1,2}/[A-Za-z]{3}/\d{4})\b');
for (int i = 0; i < lines.length; i++) {
final up = lines[i].toUpperCase();
if (up.contains('BIRTH') || up.contains('DOB') || lines[i].contains('ትውልድ')) {
final combined = '${lines[i]} ${i + 1 < lines.length ? lines[i + 1] : ''}';
final List found = dateRegex.allMatches(combined).map((m) => m.group(0)!).toList();
if (found.isNotEmpty) {
etDob = found[0];
grDob = found.length > 1 ? found[1] : found[0];
break;
}
}
}
if (etDob.isEmpty) {
final List allDates = dateRegex.allMatches(text).map((m) => m.group(0)!).toList();
final List birthDates = allDates.where((d) {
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
final hasFaydaMarkers = upperText.contains('ETHIOPIA') || upperText.contains('DIGITAL') || upperText.contains('FAN') || fan.isNotEmpty;
if (!hasFaydaMarkers || (fan.isEmpty && etDob.isEmpty)) {
return false;
}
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
bool isFemale = upperText.contains('FEMALE') || text.contains('ሴት');
String sAm = isFemale ? 'ሴት' : 'ወንድ', sEn = isFemale ? 'Female' : 'Male';
final List amNames = lines.where((l) => RegExp(r'^[\u1200-\u137F\s]+$').hasMatch(l) && l.trim().split(RegExp(r'\s+')).length >= 2).toList();
final List enNames = lines.where((l) {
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
final List enP = enNames.isNotEmpty ? enNames.first.trim().split(RegExp(r'\s+')) : [];
final List amP = amNames.isNotEmpty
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
return true;
}
bool _parseBackFayda(List lines, String text, bool isMember) {
final cleanedNoSpace = text.replaceAll(RegExp(r'[\s-]'), '');
final phoneMatch = RegExp(r'(09\d{8}|2519\d{8}|07\d{8}|2517\d{8})').firstMatch(cleanedNoSpace);
final phone9 = phoneMatch != null ? _to9Digits(phoneMatch.group(0)!) : '';
int addrStartIdx = -1;
for (int i = 0; i < lines.length; i++) {
if (lines[i].toUpperCase().contains('ADDRESS') || lines[i].contains('አድራሻ')) {
addrStartIdx = i + 1;
break;
}
}
final postAddrLines = addrStartIdx != -1 ? lines.sublist(addrStartIdx) : lines;
final List enAddr = [];
final List amAddr = [];
for (final l in postAddrLines) {
final up = l.toUpperCase();
if (up.contains('FIN') || up.contains('PHONE') || up.contains('NATIONAL') || up.contains('ETHIOPIA') || up.contains('DISCLAIMER') || l.contains('ስልክ')) {
continue;
}
final noSpace = l.replaceAll(RegExp(r'[\s-]'), '');
if (noSpace.startsWith('09') || noSpace.startsWith('07') || noSpace.startsWith('251') || noSpace.length >= 12) {
continue;
}
if (RegExp(r'[\u1200-\u137F]').hasMatch(l)) {
amAddr.add(l.trim());
} else if (RegExp(r'[A-Za-z0-9]').hasMatch(l)) {
enAddr.add(l.trim());
}
}
if (phone9.isEmpty && enAddr.isEmpty && amAddr.isEmpty) {
return false;
}
final cEn = enAddr.isNotEmpty ? enAddr[0] : '';
final scEn = enAddr.length > 1 ? enAddr[1] : '';
final wEn = enAddr.length > 2 ? enAddr[2] : '';
final cAm = amAddr.isNotEmpty ? amAddr[0] : _enToAmharic(cEn);
final scAm = amAddr.length > 1 ? amAddr[1] : _enToAmharic(scEn);
final wAm = amAddr.length > 2 ? amAddr[2] : _enToAmharic(wEn);
setState(() {
if (isMember) {
_phoneCtrl.text = phone9;
_cityAm.text = cAm;
_cityEn.text = cEn;
_subCityAm.text = scAm;
_subCityEn.text = scEn;
_woredaAm.text = wAm;
_woredaEn.text = wEn;
} else {
_bphoneCtrl.text = phone9;
_bcityAm.text = cAm;
_bcityEn.text = cEn;
_bsubCityAm.text = scAm;
_bsubCityEn.text = scEn;
_bworedaAm.text = wAm;
_bworedaEn.text = wEn;
}
});
return true;
}
void _parseReceiptText(String text, List lines) {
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
_showAlert('ከደረሰኙ ላይ የሚከተሉት መረጃዎች አልተሟሉም፦\n• ${missing.join('\n• ')}\n\nእባክዎ ግልጽ የሆነ የደረሰኝ ፎቶ ወይም PDF በማስገባት ያሟሉ!');
}
}
Future _pickPaymentReceipt() async {
final choice = await showModalBottomSheet(
context: context,
backgroundColor: const Color(0xFF161B22),
builder: (BuildContext ctx) => SafeArea(
child: Wrap(
children: [
ListTile(
leading: const Icon(Icons.image, color: Color(0xFFE5B822)),
title: const Text('የደረሰኝ ፎቶ / Screenshot ምረጥ', style: TextStyle(color: Colors.white)),
onTap: () => Navigator.of(ctx).pop('image'),
),
ListTile(
leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
title: const Text('የደረሰኝ PDF ፋይል ምረጥ', style: TextStyle(color: Colors.white)),
onTap: () => Navigator.of(ctx).pop('pdf'),
),
],
),
),
);
if (choice == null) return;
if (choice == 'image') {
final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 100);
if (picked == null) return;
setState(() {
_isScanning = true;
_receiptFilePath = picked.path;
_receiptFileName = picked.name;
});
try {
final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
final recognized = await recognizer.processImage(InputImage.fromFilePath(picked.path));
await recognizer.close();
final List lines = recognized.blocks.expand((b) => b.lines).map((l) => l.text.trim()).toList();
_parseReceiptText(recognized.text, lines);
} catch (e) {
_showAlert('ደረሰኙን ማንበብ አልተቻለም: $e');
} finally {
if (mounted) setState(() => _isScanning = false);
}
} else if (choice == 'pdf') {
final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
if (result == null || result.files.single.path == null) return;
final path = result.files.single.path!;
final name = result.files.single.name;
setState(() {
_isScanning = true;
_receiptFilePath = path;
_receiptFileName = name;
});
try {
final bytes = await File(path).readAsBytes();
final rawText = latin1.decode(bytes, allowInvalid: true);
final readable = rawText.replaceAll(RegExp(r'[^\x20-\x7E\n]'), ' ');
final List lines = readable.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
_parseReceiptText(readable, lines);
} catch (e) {
_showAlert('PDF ደረሰኙን ማንበብ አልተቻለም: $e');
} finally {
if (mounted) setState(() => _isScanning = false);
}
}
}
Widget _lockedBox(TextEditingController ctrl, String label, {bool isPhone9 = false}) {
return TextFormField(
controller: ctrl,
readOnly: true,
style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
decoration: InputDecoration(
labelText: label,
prefixText: isPhone9 ? '+251 ' : null,
prefixStyle: const TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 12),
labelStyle: const TextStyle(fontSize: 11, color: Colors.white70),
filled: true,
fillColor: const Color(0xFF0D1117),
suffixIcon: const Icon(Icons.lock, size: 13, color: Color(0xFFE5B822)),
contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade800)),
border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
),
validator: (v) {
if (v == null || v.trim().isEmpty) return 'እባክዎ ያሟሉ';
if (isPhone9 && _to9Digits(v).length != 9) return '9 አሃዝ ስልክ ያስፈልጋል';
return null;
},
);
}
Widget _pickerTile({
required String label,
required String hint,
required String? currentValue,
required List items,
required ValueChanged onSelected,
}) {
return InkWell(
onTap: () {
showModalBottomSheet(
context: context,
backgroundColor: const Color(0xFF161B22),
builder: (BuildContext ctx) => SafeArea(
child: ListView(
shrinkWrap: true,
children: items.map((item) {
return ListTile(
title: Text(item, style: const TextStyle(color: Colors.white, fontSize: 13.5)),
trailing: currentValue == item ? const Icon(Icons.check, color: Color(0xFFE5B822)) : null,
onTap: () {
onSelected(item);
Navigator.of(ctx).pop();
},
);
}).toList(),
),
),
);
},
child: Container(
width: double.infinity,
padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
decoration: BoxDecoration(
color: const Color(0xFF0D1117),
borderRadius: BorderRadius.circular(8),
border: Border.all(color: currentValue != null ? const Color(0xFF0F6B4B) : Colors.grey.shade700),
),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(label, style: const TextStyle(color: Color(0xFFE5B822), fontSize: 11)),
const SizedBox(height: 3),
Text(
currentValue ?? hint,
style: TextStyle(color: currentValue != null ? Colors.white : Colors.white60, fontSize: 13),
),
],
),
),
const Icon(Icons.arrow_drop_down, color: Color(0xFFE5B822)),
],
),
),
);
}
Widget _faydaUploadRow({
required String label,
required IconData icon,
required String? cardImagePath,
required VoidCallback onUploadOrReplace,
required VoidCallback onDelete,
}) {
return Container(
margin: const EdgeInsets.only(bottom: 8),
padding: const EdgeInsets.all(8),
decoration: BoxDecoration(
color: const Color(0xFF0D1117),
borderRadius: BorderRadius.circular(10),
border: Border.all(color: cardImagePath != null ? const Color(0xFF0F6B4B) : Colors.grey.shade800),
),
child: Row(
children: [
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFF0F6B4B),
foregroundColor: Colors.white,
),
onPressed: onUploadOrReplace,
icon: Icon(icon, size: 17, color: const Color(0xFFE5B822)),
label: Text(cardImagePath == null ? label : '$label (ቀይር)', style: const TextStyle(fontSize: 12)),
),
if (cardImagePath != null)
Row(
children: [
TextButton.icon(
onPressed: () => _previewImage(label, cardImagePath),
icon: const Icon(Icons.visibility, size: 15, color: Color(0xFFE5B822)),
label: const Text('እይ', style: TextStyle(color: Color(0xFFE5B822), fontSize: 11)),
),
TextButton.icon(
onPressed: onDelete,
icon: const Icon(Icons.delete, size: 15, color: Colors.redAccent),
label: const Text('አጥፋ', style: TextStyle(color: Colors.redAccent, fontSize: 11)),
),
],
),
],
),
),
const SizedBox(width: 10),
GestureDetector(
onTap: cardImagePath != null ? () => _previewImage(label, cardImagePath) : onUploadOrReplace,
child: Container(
width: 82,
height: 54,
decoration: BoxDecoration(
color: const Color(0xFF161B22),
borderRadius: BorderRadius.circular(8),
border: Border.all(color: const Color(0xFFE5B822).withValues(alpha: 0.6)),
),
child: cardImagePath != null
? ClipRRect(borderRadius: BorderRadius.circular(7), child: Image.file(File(cardImagePath), fit: BoxFit.cover))
: const Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(Icons.add_a_photo, size: 18, color: Colors.white54),
Text('ካርድ ፎቶ', style: TextStyle(fontSize: 9, color: Colors.white54)),
],
),
),
),
],
),
);
}
Widget _buildFaydaSection({
required String title,
required bool isMember,
required String? photoPath,
required String? frontCardPath,
required String? backCardPath,
required TextEditingController fanCtrl,
required TextEditingController fAm,
required TextEditingController mAm,
required TextEditingController lAm,
required TextEditingController fEn,
required TextEditingController mEn,
required TextEditingController lEn,
required TextEditingController dobEt,
required TextEditingController dobGr,
required TextEditingController ageCtrl,
required TextEditingController sexAm,
required TextEditingController sexEn,
required TextEditingController phoneCtrl,
required TextEditingController cityAm,
required TextEditingController cityEn,
required TextEditingController subCityAm,
required TextEditingController subCityEn,
required TextEditingController woredaAm,
required TextEditingController woredaEn,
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
_faydaUploadRow(
label: '1. ፋይዳ ፊት (Front)',
icon: Icons.credit_card,
cardImagePath: frontCardPath,
onUploadOrReplace: () => _scanFaydaCard(isMember: isMember, isFront: true),
onDelete: () => _clearFaydaData(isMember: isMember, isFront: true),
),
_faydaUploadRow(
label: '2. ፋይዳ ጀርባ (Back)',
icon: Icons.qr_code,
cardImagePath: backCardPath,
onUploadOrReplace: () => _scanFaydaCard(isMember: isMember, isFront: false),
onDelete: () => _clearFaydaData(isMember: isMember, isFront: false),
),
const SizedBox(height: 8),
Center(
child: Container(
width: 90,
height: 90,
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
Icon(Icons.person, size: 34, color: Color(0xFFE5B822)),
Text('ጉርድ ፎቶ (Auto)', style: TextStyle(fontSize: 9, color: Colors.white70)),
],
),
),
),
const SizedBox(height: 12),
_lockedBox(fanCtrl, 'የፋይዳ ካርድ ቁጥር / Fayda Card Number (FAN)'),
const SizedBox(height: 8),
Row(children: [Expanded(child: _lockedBox(fAm, 'ስም (አማርኛ)')), const SizedBox(width: 8), Expanded(child: _lockedBox(fEn, 'First Name (EN)'))]),
const SizedBox(height: 6),
Row(children: [Expanded(child: _lockedBox(mAm, 'የአባት ስም (አማርኛ)')), const SizedBox(width: 8), Expanded(child: _lockedBox(mEn, 'Father Name (EN)'))]),
const SizedBox(height: 6),
Row(children: [Expanded(child: _lockedBox(lAm, 'የአያት ስም (አማርኛ)')), const SizedBox(width: 8), Expanded(child: _lockedBox(lEn, 'Grandfather (EN)'))]),
const SizedBox(height: 8),
Row(children: [Expanded(child: _lockedBox(dobEt, 'የትውልድ ቀን (EC)')), const SizedBox(width: 8), Expanded(child: _lockedBox(dobGr, 'Date of Birth (GC)'))]),
const SizedBox(height: 6),
_lockedBox(ageCtrl, 'ዕድሜ / Age (ከትውልድ ቀን የተሰላ)'),
const SizedBox(height: 8),
Row(children: [Expanded(child: _lockedBox(sexAm, 'ጾታ (አማርኛ)')), const SizedBox(width: 8), Expanded(child: _lockedBox(sexEn, 'Sex (English)'))]),
const SizedBox(height: 8),
_lockedBox(phoneCtrl, 'ስልክ ቁጥር (9 አሃዝ ብቻ)', isPhone9: true),
const SizedBox(height: 6),
Row(children: [Expanded(child: _lockedBox(cityAm, 'ከተማ (አማርኛ)')), const SizedBox(width: 8), Expanded(child: _lockedBox(cityEn, 'City (EN)'))]),
const SizedBox(height: 6),
Row(children: [Expanded(child: _lockedBox(subCityAm, 'ክፍለ ከተማ (አማርኛ)')), const SizedBox(width: 8), Expanded(child: _lockedBox(subCityEn, 'Sub-City (EN)'))]),
const SizedBox(height: 6),
Row(children: [Expanded(child: _lockedBox(woredaAm, 'ወረዳ (አማርኛ)')), const SizedBox(width: 8), Expanded(child: _lockedBox(woredaEn, 'Woreda (EN)'))]),
],
),
);
}
void _submitRegistration() {
if (!_formKey.currentState!.validate()) {
_showAlert('ያልተሟሉ መረጃዎች አሉ። እባክዎ ሁሉንም ሳጥኖች አሟሉ!');
return;
}
if (_selectedOccupation == null || _selectedRelation == null) {
_showAlert('እባክዎ የሥራ ዘርፍ እና የወራሽ ዝምድና አይነት ይምረጡ!');
return;
}
if (_memberPhotoPath == null || _benPhotoPath == null || _receiptFilePath == null) {
_showAlert('እባክዎ የአባል ፋይዳ፣ የወራሽ ፋይዳ እና የክፍያ ደረሰኝ (ፎቶ ወይም PDF) መግባታቸውን ያረጋግጡ!');
return;
}
final provider = Provider.of(context, listen: false);
final newSavingId = provider.nextSavingId();
final newLoanId = provider.nextLoanId();
final fullName = '${_fNameAm.text} ${_mNameAm.text} ${_lNameAm.text}'.trim();
final member = MemberModel(
id: newSavingId,
loanAccountId: newLoanId,
firstNameAm: _fNameAm.text,
fatherNameAm: _mNameAm.text,
grandFatherNameAm: _lNameAm.text,
firstNameEn: _fNameEn.text,
fatherNameEn: _mNameEn.text,
grandFatherNameEn: _lNameEn.text,
dobEthiopian: _dobEt.text,
dobGregorian: _dobGr.text,
age: int.tryParse(_ageCtrl.text) ?? 18,
genderAm: _sexAm.text,
genderEn: _sexEn.text,
faydaFan: _fanCtrl.text,
photoPath: _memberPhotoPath,
phone: _to9Digits(_phoneCtrl.text),
cityAm: _cityAm.text,
cityEn: _cityEn.text,
subCityAm: _subCityAm.text,
subCityEn: _subCityEn.text,
woredaAm: _woredaAm.text,
woredaEn: _woredaEn.text,
occupation: _selectedOccupation!,
pin: _pinCtrl.text.trim(),
isApproved: false,
benFirstNameAm: _bfNameAm.text,
benFatherNameAm: _bmNameAm.text,
benGrandFatherNameAm: _blNameAm.text,
benFirstNameEn: _bfNameEn.text,
benFatherNameEn: _bmNameEn.text,
benGrandFatherNameEn: _blNameEn.text,
benDobEthiopian: _bdobEt.text,
benDobGregorian: _bdobGr.text,
benAge: int.tryParse(_bageCtrl.text) ?? 18,
benGenderAm: _bsexAm.text,
benGenderEn: _bsexEn.text,
benFaydaFan: _bfanCtrl.text,
benPhotoPath: _benPhotoPath,
benPhone: _to9Digits(_bphoneCtrl.text),
benCityAm: _bcityAm.text,
benCityEn: _bcityEn.text,
benSubCityAm: _bsubCityAm.text,
benSubCityEn: _bsubCityEn.text,
benWoredaAm: _bworedaAm.text,
benWoredaEn: _bworedaEn.text,
benRelationship: _selectedRelation!,
);
final payment = PaymentRequestModel(
id: 'PAY-${DateTime.now().millisecondsSinceEpoch}',
memberId: newSavingId,
memberName: fullName,
type: _selectedPayType,
amount: double.tryParse(_grossAmountCtrl.text) ?? 0.0,
bankServiceCharge: double.tryParse(_serviceChargeCtrl.text) ?? 0.0,
netAmount: double.tryParse(_netAmountCtrl.text) ?? 0.0,
receiptNo: _receiptNoCtrl.text,
paymentDate: _payDateCtrl.text,
receiptImagePath: _receiptFilePath,
isApproved: false,
);
provider.registerMember(member);
provider.submitPayment(payment);
Navigator.pop(context);
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('ምዝገባ ተልኳል! ቁጠባ: $newSavingId | ብድር: $newLoanId')),
);
}
@override
Widget build(BuildContext context) {
final provider = Provider.of(context);
final isAm = provider.isAmharic;
return Scaffold(
backgroundColor: const Color(0xFF0D1117),
appBar: AppBar(
backgroundColor: const Color(0xFF161B22),
foregroundColor: const Color(0xFFE5B822),
title: Text(isAm ? 'የአዲስ አባል ምዝገባ (Sign Up)' : 'New Member Sign Up'),
actions: [
TextButton.icon(
onPressed: provider.toggleLanguage,
icon: const Icon(Icons.language, color: Color(0xFFE5B822), size: 18),
label: Text(isAm ? 'EN' : 'አማ', style: const TextStyle(color: Colors.white, fontSize: 12)),
),
],
),
body: Container(
color: const Color(0xFF0D1117),
child: _isScanning
? const Center(child: CircularProgressIndicator(color: Color(0xFFE5B822)))
: Form(
key: _formKey,
child: ListView(
padding: const EdgeInsets.all(12),
children: [
_buildFaydaSection(
title: 'ሀ. የአባል መረጃ (ከፋይዳ ካርድ)',
isMember: true,
photoPath: _memberPhotoPath,
frontCardPath: _memberFrontPath,
backCardPath: _memberBackPath,
fanCtrl: _fanCtrl,
fAm: _fNameAm,
mAm: _mNameAm,
lAm: _lNameAm,
fEn: _fNameEn,
mEn: _mNameEn,
lEn: _lNameEn,
dobEt: _dobEt,
dobGr: _dobGr,
ageCtrl: _ageCtrl,
sexAm: _sexAm,
sexEn: _sexEn,
phoneCtrl: _phoneCtrl,
cityAm: _cityAm,
cityEn: _cityEn,
subCityAm: _subCityAm,
subCityEn: _subCityEn,
woredaAm: _woredaAm,
woredaEn: _woredaEn,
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
_pickerTile(
label: 'የሥራ ዘርፍ / Occupation',
hint: 'ምረጡ... (የሥራ ዘርፍ)',
currentValue: _selectedOccupation,
items: _occupations,
onSelected: (v) => setState(() => _selectedOccupation = v),
),
const SizedBox(height: 12),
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
title: 'ለ. የወራሽ መረጃ (ከወራሽ ፋይዳ ካርድ)',
isMember: false,
photoPath: _benPhotoPath,
frontCardPath: _benFrontPath,
backCardPath: _benBackPath,
fanCtrl: _bfanCtrl,
fAm: _bfNameAm,
mAm: _bmNameAm,
lAm: _blNameAm,
fEn: _bfNameEn,
mEn: _bmNameEn,
lEn: _blNameEn,
dobEt: _bdobEt,
dobGr: _bdobGr,
ageCtrl: _bageCtrl,
sexAm: _bsexAm,
sexEn: _bsexEn,
phoneCtrl: _bphoneCtrl,
cityAm: _bcityAm,
cityEn: _bcityEn,
subCityAm: _bsubCityAm,
subCityEn: _bsubCityEn,
woredaAm: _bworedaAm,
woredaEn: _bworedaEn,
),
Container(
margin: const EdgeInsets.only(bottom: 16),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: const Color(0xFF161B22),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: Colors.grey.shade800),
),
child: _pickerTile(
label: 'የዝምድና አይነት / Relationship',
hint: 'የወራሽ ዝምድና አይነት ምረጡ...',
currentValue: _selectedRelation,
items: _relationships,
onSelected: (v) => setState(() => _selectedRelation = v),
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
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
const Text('ሐ. የክፍያ ደረሰኝ (ፎቶ ወይም PDF)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFE5B822))),
const SizedBox(height: 10),
ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
onPressed: _pickPaymentReceipt,
icon: const Icon(Icons.upload_file),
label: Text(_receiptFileName == null ? 'የክፍያ ደረሰኝ (ፎቶ ወይም PDF) አስገባ' : 'ተጭኗል: $_receiptFileName (ቀይር)'),
),
const SizedBox(height: 10),
Row(children: [Expanded(child: _lockedBox(_payDateCtrl, 'የተከፈለበት ቀን (Date)')), const SizedBox(width: 6), Expanded(child: _lockedBox(_receiptNoCtrl, 'የደረሰኝ ቁጥር (Ref No)'))]),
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
),
);
}
}
