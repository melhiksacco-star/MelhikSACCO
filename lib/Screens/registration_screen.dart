import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/sacco_models.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  int _currentStep = 0;
  final ImagePicker _picker = ImagePicker();

  final _faydaCtrl = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _fatherNameCtrl = TextEditingController();
  final _grandFatherCtrl = TextEditingController();
  final _firstNameAmCtrl = TextEditingController();
  final _fatherNameAmCtrl = TextEditingController();
  final _grandFatherAmCtrl = TextEditingController();
  final _dobEthCtrl = TextEditingController();
  final _cityAmCtrl = TextEditingController();
  final _cityEnCtrl = TextEditingController();
  final _subCityAmCtrl = TextEditingController();
  final _subCityEnCtrl = TextEditingController();
  final _woredaAmCtrl = TextEditingController();
  final _woredaEnCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  bool _lockMemberFayda = false;
  bool _lockMemberName = false;
  bool _lockMemberDob = false;

  String _gender = 'ወንድ';
  String _occupation = 'የመንግሥት ሠራተኛ';
  String? _faydaFrontPath;
  String? _faydaBackPath;
  String? _passportPhotoPath;

  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  bool _otpVerified = false;

  final _benFaydaCtrl = TextEditingController();
  final _benFirstCtrl = TextEditingController();
  final _benFatherCtrl = TextEditingController();
  final _benGrandFatherCtrl = TextEditingController();
  final _benPhoneCtrl = TextEditingController();
  final _benDobCtrl = TextEditingController();
  final _benAgeCtrl = TextEditingController();

  bool _lockBenFayda = false;
  bool _lockBenName = false;
  String? _benFaydaFrontPath;
  String? _benFaydaBackPath;
  String _benGender = 'ሴት';
  String _benRelation = 'የትዳር አጋር';

  final _regFeeCtrl = TextEditingController(text: '500');
  final _shareFeeCtrl = TextEditingController(text: '1000');
  final _savingFeeCtrl = TextEditingController(text: '1000');
  final _serviceFeeCtrl = TextEditingController(text: '200');
  final _receiptNoCtrl = TextEditingController();
  final _receiptPaidCtrl = TextEditingController();
  final _bankChargeCtrl = TextEditingController();
  final _netPaidCtrl = TextEditingController();
  final _paymentEthDateCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _confirmPinCtrl = TextEditingController();
  String? _receiptImgPath;

  final List<String> _occupationOptions = [
    'የመንግሥት ሠራተኛ',
    'የግል ድርጅት ሠራተኛ',
    'የግል',
  ];

  final List<String> _relationshipOptions = [
    'አባት',
    'እናት',
    'አያት',
    'ልጅ',
    'የትዳር አጋር',
    'ወንድም',
    'እህት',
    'አጎት',
    'አክስት',
    'የአጎት/አክስት ልጅ',
    'ሌላ',
  ];

  @override
  void initState() {
    super.initState();
    _paymentEthDateCtrl.text = _toEthiopianDateString(DateTime.now());
    _regFeeCtrl.addListener(_recalculateTotal);
    _shareFeeCtrl.addListener(_recalculateTotal);
    _savingFeeCtrl.addListener(_recalculateTotal);
    _serviceFeeCtrl.addListener(_recalculateTotal);
  }

  void _recalculateTotal() {
    if (mounted) setState(() {});
  }

  void _recalculateNetPaid() {
    final paid = double.tryParse(_receiptPaidCtrl.text.replaceAll(',', '').trim());
    final charge = double.tryParse(_bankChargeCtrl.text.replaceAll(',', '').trim());
    if (paid != null && charge != null && paid >= charge) {
      _netPaidCtrl.text = (paid - charge).toStringAsFixed(2);
    } else {
      _netPaidCtrl.clear();
    }
  }

  double get _totalRegistrationDeposit {
    final reg = double.tryParse(_regFeeCtrl.text.trim()) ?? 0;
    final share = double.tryParse(_shareFeeCtrl.text.trim()) ?? 0;
    final saving = double.tryParse(_savingFeeCtrl.text.trim()) ?? 0;
    final service = double.tryParse(_serviceFeeCtrl.text.trim()) ?? 0;
    return reg + share + saving + service;
  }

  @override
  void dispose() {
    _faydaCtrl.dispose();
    _firstNameCtrl.dispose();
    _fatherNameCtrl.dispose();
    _grandFatherCtrl.dispose();
    _firstNameAmCtrl.dispose();
    _fatherNameAmCtrl.dispose();
    _grandFatherAmCtrl.dispose();
    _dobEthCtrl.dispose();
    _cityAmCtrl.dispose();
    _cityEnCtrl.dispose();
    _subCityAmCtrl.dispose();
    _subCityEnCtrl.dispose();
    _woredaAmCtrl.dispose();
    _woredaEnCtrl.dispose();
    _dobCtrl.dispose();
    _ageCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _benFaydaCtrl.dispose();
    _benFirstCtrl.dispose();
    _benFatherCtrl.dispose();
    _benGrandFatherCtrl.dispose();
    _benPhoneCtrl.dispose();
    _benDobCtrl.dispose();
    _benAgeCtrl.dispose();
    _regFeeCtrl.dispose();
    _shareFeeCtrl.dispose();
    _savingFeeCtrl.dispose();
    _serviceFeeCtrl.dispose();
    _receiptNoCtrl.dispose();
    _receiptPaidCtrl.dispose();
    _bankChargeCtrl.dispose();
    _netPaidCtrl.dispose();
    _paymentEthDateCtrl.dispose();
    _pinCtrl.dispose();
    _confirmPinCtrl.dispose();
    super.dispose();
  }

  String _toEthiopianDateString(DateTime greg) {
    final jdn = _gregorianToJdn(greg.year, greg.month, greg.day);
    const jdEpochOffset = 1723856;
    final r = (jdn - jdEpochOffset) % 1461;
    final n = (r % 365) + 365 * (r ~/ 1460);
    final ethYear = 4 * ((jdn - jdEpochOffset) ~/ 1461) + (r ~/ 365) - (r ~/ 1460);
    final ethMonth = (n ~/ 30) + 1;
    final ethDay = (n % 30) + 1;
    return '${ethDay.toString().padLeft(2, '0')}/${ethMonth.toString().padLeft(2, '0')}/$ethYear ዓ.ም';
  }

  int _gregorianToJdn(int y, int m, int d) {
    final a = (14 - m) ~/ 12;
    final y2 = y + 4800 - a;
    final m2 = m + 12 * a - 3;
    return d + ((153 * m2 + 2) ~/ 5) + 365 * y2 + (y2 ~/ 4) - (y2 ~/ 100) + (y2 ~/ 400) - 32045;
  }

  DateTime? _parseGregorianDob(String value) {
    final v = value.trim();
    for (final pattern in ['yyyy/MM/dd', 'yyyy-MM-dd', 'dd/MM/yyyy', 'dd-MM-yyyy', 'dd MMM yyyy', 'd MMM yyyy', 'dd/MMM/yyyy']) {
      try {
        return DateFormat(pattern, 'en_US').parseStrict(v);
      } catch (_) {}
    }
    return null;
  }

  int _ageOn(DateTime birthDate) {
    final today = DateTime.now();
    var years = today.year - birthDate.year;
    if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
      years--;
    }
    return years;
  }

  Future<String?> _cropPortraitFromFayda(String sourcePath) async {
    try {
      final bytes = await File(sourcePath).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return sourcePath;

      final cropX = (decoded.width * 0.04).round();
      final cropY = (decoded.height * 0.22).round();
      final cropW = (decoded.width * 0.30).round();
      final cropH = (decoded.height * 0.62).round();

      final cropped = img.copyCrop(
        decoded,
        x: cropX.clamp(0, decoded.width - 1),
        y: cropY.clamp(0, decoded.height - 1),
        width: cropW.clamp(1, decoded.width - cropX),
        height: cropH.clamp(1, decoded.height - cropY),
      );

      final dir = await getApplicationDocumentsDirectory();
      final outPath = '${dir.path}/fayda_portrait_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(outPath).writeAsBytes(img.encodeJpg(cropped, quality: 90));
      return outPath;
    } catch (_) {
      return sourcePath;
    }
  }

  Future<Map<String, String>> _extractFaydaDetails(String imagePath) async {
    final result = <String, String>{};
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final recognized = await recognizer.processImage(inputImage);
      await recognizer.close();

      final rawText = recognized.text;
      final digitsOnly = rawText.replaceAll(RegExp(r'[^0-9]'), '');
      final fanMatch = RegExp(r'\d{16}').firstMatch(digitsOnly);
      if (fanMatch != null) {
        result['fan'] = fanMatch.group(0)!;
      }

      final dobMatch = RegExp(
        r'(\d{4}[\/\-]\d{2}[\/\-]\d{2}|\d{2}[\/\-]\d{2}[\/\-]\d{4}|\d{1,2}\s+[A-Za-z]{3,9}\s+\d{4})',
      ).firstMatch(rawText);
      if (dobMatch != null) {
        result['dob'] = dobMatch.group(0)!;
        final yearMatch = RegExp(r'(19|20)\d{2}').firstMatch(result['dob']!);
        if (yearMatch != null) {
          final birthYear = int.tryParse(yearMatch.group(0)!);
          if (birthYear != null) {
            final calcAge = DateTime.now().year - birthYear;
            if (calcAge > 0 && calcAge < 120) {
              result['age'] = calcAge.toString();
            }
          }
        }
      }

      final lines = rawText.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
      for (final line in lines) {
        final upper = line.toUpperCase();
        if (upper.contains('ETHIOPIA') ||
            upper.contains('FAYDA') ||
            upper.contains('DIGITAL') ||
            upper.contains('NATIONAL') ||
            upper.contains('DATE') ||
            upper.contains('SEX') ||
            upper.contains('FAN')) {
          continue;
        }
        final words = line.split(RegExp(r'\s+')).where((w) => RegExp(r'^[A-Za-z]{2,}$').hasMatch(w)).toList();
        if (words.length >= 3) {
          result['firstName'] = words[0];
          result['fatherName'] = words[1];
          result['grandFatherName'] = words[2];
          break;
        }
      }
    } catch (_) {}
    return result;
  }

  Future<void> _scanMemberFayda(bool isFront) async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() {
      if (isFront) {
        _faydaFrontPath = picked.path;
      } else {
        _faydaBackPath = picked.path;
      }
    });

    if (isFront) {
      final croppedPath = await _cropPortraitFromFayda(picked.path);
      if (croppedPath != null && mounted) {
        setState(() => _passportPhotoPath = croppedPath);
      }
    }

    final parsed = await _extractFaydaDetails(picked.path);
    if (!mounted) return;

    setState(() {
      if (parsed['fan'] != null) {
        _faydaCtrl.text = parsed['fan']!;
        _lockMemberFayda = true;
      }
      if (parsed['firstName'] != null) {
        _firstNameCtrl.text = parsed['firstName']!;
        _fatherNameCtrl.text = parsed['fatherName'] ?? '';
        _grandFatherCtrl.text = parsed['grandFatherName'] ?? '';
        _lockMemberName = true;
      }
      if (parsed['dob'] != null) {
        _dobCtrl.text = parsed['dob']!;
        _lockMemberDob = true;
        final parsedDob = _parseGregorianDob(parsed['dob']!);
        if (parsedDob != null) {
          _dobEthCtrl.text = _toEthiopianDateString(parsedDob);
          final calculatedAge = _ageOn(parsedDob);
          if (calculatedAge >= 0 && calculatedAge <= 120) {
            _ageCtrl.text = calculatedAge.toString();
          }
        }
      }
      if (_ageCtrl.text.isEmpty && parsed['age'] != null) {
        _ageCtrl.text = parsed['age']!;
      }
    });
  }

  Future<void> _scanBeneficiaryFayda(bool isFront) async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() {
      if (isFront) {
        _benFaydaFrontPath = picked.path;
      } else {
        _benFaydaBackPath = picked.path;
      }
    });

    final parsed = await _extractFaydaDetails(picked.path);
    if (!mounted) return;

    setState(() {
      if (parsed['fan'] != null) {
        _benFaydaCtrl.text = parsed['fan']!;
        _lockBenFayda = true;
      }
      if (parsed['firstName'] != null) {
        _benFirstCtrl.text = parsed['firstName']!;
        _benFatherCtrl.text = parsed['fatherName'] ?? '';
        _benGrandFatherCtrl.text = parsed['grandFatherName'] ?? '';
        _lockBenName = true;
      }
      if (parsed['dob'] != null) {
        _benDobCtrl.text = parsed['dob']!;
        final parsedDob = _parseGregorianDob(parsed['dob']!);
        if (parsedDob != null) _benAgeCtrl.text = _ageOn(parsedDob).toString();
      }
    });
  }

  Future<void> _scanReceiptScreenshot() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => _receiptImgPath = picked.path);

    try {
      final inputImage = InputImage.fromFilePath(picked.path);
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final recognized = await recognizer.processImage(inputImage);
      await recognizer.close();

      final text = recognized.text;

      final refMatch = RegExp(r'\b(FT[A-Z0-9]{8,14}|[A-Z]{2,3}[0-9]{8,14}|[0-9]{10,16})\b').firstMatch(text);
      if (refMatch != null) {
        _receiptNoCtrl.text = refMatch.group(0)!;
      }

      // Best-effort OCR: only values explicitly associated with amount/charge
      // labels are used; uncertain values are left blank for manual review.
      double? amountFromLine(String line) {
        final matches = RegExp(r'(?:ETB|Birr)?\s*([0-9][0-9,]*\.?[0-9]{0,2})\s*(?:ETB|Birr)?', caseSensitive: false)
            .allMatches(line).toList();
        if (matches.isEmpty) return null;
        final raw = matches.last.group(1)!.replaceAll(',', '');
        return double.tryParse(raw);
      }
      double? receiptAmount;
      double? bankCharge;
      for (final line in text.split('\n')) {
        final lower = line.toLowerCase();
        if (lower.contains('charge') || lower.contains('service fee') || lower.contains('commission')) {
          bankCharge ??= amountFromLine(line);
        } else if (lower.contains('total') || lower.contains('amount') || lower.contains('paid')) {
          receiptAmount ??= amountFromLine(line);
        }
      }
      if (receiptAmount != null) _receiptPaidCtrl.text = receiptAmount.toStringAsFixed(2);
      if (bankCharge != null) _bankChargeCtrl.text = bankCharge.toStringAsFixed(2);
      _recalculateNetPaid();

      DateTime? parsedGregDate;
      final isoMatch = RegExp(r'(20\d{2})[\/\-](\d{1,2})[\/\-](\d{1,2})').firstMatch(text);
      final dmyMatch = RegExp(r'(\d{1,2})[\/\-](\d{1,2})[\/\-](20\d{2})').firstMatch(text);

      if (isoMatch != null) {
        final y = int.parse(isoMatch.group(1)!);
        final m = int.parse(isoMatch.group(2)!);
        final d = int.parse(isoMatch.group(3)!);
        parsedGregDate = DateTime(y, m, d);
      } else if (dmyMatch != null) {
        final d = int.parse(dmyMatch.group(1)!);
        final m = int.parse(dmyMatch.group(2)!);
        final y = int.parse(dmyMatch.group(3)!);
        parsedGregDate = DateTime(y, m, d);
      }

      setState(() {
        if (parsedGregDate != null) {
          _paymentEthDateCtrl.text = _toEthiopianDateString(parsedGregDate!);
        } else {
          _paymentEthDateCtrl.clear();
        }
      });
    } catch (_) {}
  }

  void _showMsg(String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppTheme.danger : AppTheme.success,
      ),
    );
  }

  void _onStepContinue(SaccoProvider provider) {
    final isAm = provider.isAmharic;

    if (_currentStep == 0) {
      if (_faydaCtrl.text.trim().length != 16) {
        _showMsg(isAm ? 'እባክዎ ባለ 16-አሃዝ የፋይዳ ቁጥር ያስገቡ' : 'Please enter a 16-digit Fayda FAN');
        return;
      }
      if (_firstNameCtrl.text.trim().isEmpty ||
          _fatherNameCtrl.text.trim().isEmpty ||
          _grandFatherCtrl.text.trim().isEmpty) {
        _showMsg(isAm ? 'እባክዎ ሙሉ ስምዎን እስከ አያት ያስገቡ' : 'Please enter your full name');
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      if (_phoneCtrl.text.trim().length != 9) {
        _showMsg(isAm ? 'ባለ 9 አሃዝ ስልክ ቁጥር ያስገቡ' : 'Enter a valid 9-digit phone number');
        return;
      }
      if (!_otpVerified) {
        _showMsg(isAm ? 'እባክዎ መጀመሪያ የ OTP ኮድ ያረጋግጡ' : 'Please verify your OTP code first');
        return;
      }
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      if (_benFirstCtrl.text.trim().isEmpty ||
          _benFatherCtrl.text.trim().isEmpty ||
          _benPhoneCtrl.text.trim().length != 9) {
        _showMsg(isAm ? 'እባክዎ የወራሽ መረጃ እና ስልክ በትክክል ይሙሉ' : 'Fill valid beneficiary details');
        return;
      }
      setState(() => _currentStep = 3);
    } else if (_currentStep == 3) {
      if (_receiptNoCtrl.text.trim().isEmpty) {
        _showMsg(isAm ? 'እባክዎ የክፍያ ደረሰኝ ቁጥር ያስገቡ' : 'Enter payment receipt number');
        return;
      }
      if (_receiptImgPath != null &&
          (_paymentEthDateCtrl.text.trim().isEmpty || _receiptPaidCtrl.text.trim().isEmpty ||
           _bankChargeCtrl.text.trim().isEmpty || _netPaidCtrl.text.trim().isEmpty)) {
        _showMsg(isAm
            ? 'ደረሰኙ ላይ ያልተነበበ መረጃ አለ። ግልጽ የሆነ Screenshot እንደገና ያስገቡ።'
            : 'Some receipt details could not be read. Upload a clearer screenshot.');
        return;
      }
      if (_pinCtrl.text.length != 4 || _pinCtrl.text != _confirmPinCtrl.text) {
        _showMsg(isAm ? 'ባለ 4 አሃዝ ፒን (PIN) አልተመሳሰለም' : '4-digit PINs do not match');
        return;
      }
      _submitRegistration(provider);
    }
  }

  void _submitRegistration(SaccoProvider provider) {
    final newId = provider.generateNextMemberId();
    final ethDate = _paymentEthDateCtrl.text.trim();
    final receiptNo = _receiptNoCtrl.text.trim();

    final member = MemberModel(
      id: newId,
      firstName: _firstNameCtrl.text.trim(),
      fatherName: _fatherNameCtrl.text.trim(),
      grandFatherName: _grandFatherCtrl.text.trim(),
      faydaFan: _faydaCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      dob: _dobCtrl.text.trim().isEmpty ? '01/Jan/1995' : _dobCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text.trim()) ?? 25,
      gender: _gender,
      address: _addressCtrl.text.trim().isNotEmpty
          ? _addressCtrl.text.trim()
          : [_cityAmCtrl.text.trim(), _subCityAmCtrl.text.trim(), _woredaAmCtrl.text.trim()].where((v) => v.isNotEmpty).join(' / '),
      occupation: _occupation,
      firstNameAm: _firstNameAmCtrl.text.trim(),
      fatherNameAm: _fatherNameAmCtrl.text.trim(),
      grandFatherNameAm: _grandFatherAmCtrl.text.trim(),
      firstNameEn: _firstNameCtrl.text.trim(),
      fatherNameEn: _fatherNameCtrl.text.trim(),
      grandFatherNameEn: _grandFatherCtrl.text.trim(),
      dobGregorian: _dobCtrl.text.trim(),
      dobEthiopian: _dobEthCtrl.text.trim(),
      cityAm: _cityAmCtrl.text.trim(),
      cityEn: _cityEnCtrl.text.trim(),
      subCityAm: _subCityAmCtrl.text.trim(),
      subCityEn: _subCityEnCtrl.text.trim(),
      woredaAm: _woredaAmCtrl.text.trim(),
      woredaEn: _woredaEnCtrl.text.trim(),
      pin: _pinCtrl.text.trim(),
      isAdmin: false,
      isApproved: false,
      photoPath: _passportPhotoPath,
      benFirstName: _benFirstCtrl.text.trim(),
      benFatherName: _benFatherCtrl.text.trim(),
      benGrandFatherName: _benGrandFatherCtrl.text.trim(),
      benFaydaFan: _benFaydaCtrl.text.trim().isEmpty ? '0000000000000000' : _benFaydaCtrl.text.trim(),
      benDob: _benDobCtrl.text.trim().isEmpty ? '01/Jan/1995' : _benDobCtrl.text.trim(),
      benAge: int.tryParse(_benAgeCtrl.text.trim()) ?? 25,
      benGender: _benGender,
      benPhone: _benPhoneCtrl.text.trim(),
      benRelationship: _benRelation,
    );

    final regAmt = double.tryParse(_regFeeCtrl.text.trim()) ?? 0;
    final shareAmt = double.tryParse(_shareFeeCtrl.text.trim()) ?? 0;
    final savingAmt = double.tryParse(_savingFeeCtrl.text.trim()) ?? 0;
    final serviceAmt = double.tryParse(_serviceFeeCtrl.text.trim()) ?? 0;

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final initialPayments = <PaymentRequestModel>[];

    if (regAmt > 0) {
      initialPayments.add(PaymentRequestModel(
        id: 'PAY-${nowMs + 1}',
        memberId: newId,
        memberName: member.fullName,
        type: 'registration',
        amount: regAmt,
        receiptNo: receiptNo,
        date: ethDate,
        receiptImagePath: _receiptImgPath,
      ));
    }
    if (shareAmt > 0) {
      initialPayments.add(PaymentRequestModel(
        id: 'PAY-${nowMs + 2}',
        memberId: newId,
        memberName: member.fullName,
        type: 'shares',
        amount: shareAmt,
        receiptNo: receiptNo,
        date: ethDate,
        receiptImagePath: _receiptImgPath,
      ));
    }
    if (savingAmt > 0) {
      initialPayments.add(PaymentRequestModel(
        id: 'PAY-${nowMs + 3}',
        memberId: newId,
        memberName: member.fullName,
        type: 'savings',
        amount: savingAmt,
        receiptNo: receiptNo,
        date: ethDate,
        receiptImagePath: _receiptImgPath,
      ));
    }
    if (serviceAmt > 0) {
      initialPayments.add(PaymentRequestModel(
        id: 'PAY-${nowMs + 4}',
        memberId: newId,
        memberName: member.fullName,
        type: 'service_fee',
        amount: serviceAmt,
        receiptNo: receiptNo,
        date: ethDate,
        receiptImagePath: _receiptImgPath,
      ));
    }

    provider.registerMember(member, initialPayments: initialPayments);

    _showMsg(
      provider.isAmharic
          ? 'ምዝገባዎ ተልኳል! መለያ ቁጥርዎ፡ $newId (አስተዳዳሪ እስኪያጸድቀው ይጠብቁ)'
          : 'Registration submitted! ID: $newId (Awaiting admin approval)',
      isError: false,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAm = provider.isAmharic;
    final fmt = NumberFormat('#,##0.00', 'en_US');

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.newMemberReg),
        actions: [
          TextButton(
            onPressed: provider.toggleLanguage,
            child: Text(strings.shortLangLabel, style: const TextStyle(color: AppTheme.gold)),
          ),
        ],
      ),
      body: Stepper(
        type: StepperType.vertical,
        currentStep: _currentStep,
        onStepContinue: () => _onStepContinue(provider),
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep -= 1);
          } else {
            Navigator.of(context).pop();
          }
        },
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: Text(_currentStep == 3 ? strings.completeReg : strings.continueBtn),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: details.onStepCancel,
                  child: Text(strings.cancelBtn, style: const TextStyle(color: AppTheme.textMuted)),
                ),
              ],
            ),
          );
        },
        steps: [
          Step(
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
            title: Text(strings.step1Title, style: const TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _scanMemberFayda(true),
                        icon: Icon(
                          _faydaFrontPath != null ? Icons.check_circle : Icons.credit_card,
                          color: _faydaFrontPath != null ? AppTheme.success : AppTheme.gold,
                          size: 18,
                        ),
                        label: Text(strings.scanFaydaFront, style: const TextStyle(fontSize: 11)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _scanMemberFayda(false),
                        icon: Icon(
                          _faydaBackPath != null ? Icons.check_circle : Icons.flip_to_back,
                          color: _faydaBackPath != null ? AppTheme.success : AppTheme.gold,
                          size: 18,
                        ),
                        label: Text(strings.scanFaydaBack, style: const TextStyle(fontSize: 11)),
                      ),
                    ),
                  ],
                ),
                if (_passportPhotoPath != null) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(_passportPhotoPath!),
                            width: 95,
                            height: 110,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isAm ? 'ከፋይዳ የተቆረጠ የአባል ፎቶ ✓' : 'Cropped Fayda Photo ✓',
                          style: const TextStyle(color: AppTheme.success, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _faydaCtrl,
                  readOnly: _lockMemberFayda,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  decoration: InputDecoration(
                    labelText: strings.faydaFan,
                    suffixIcon: Icon(
                      _lockMemberFayda ? Icons.lock : Icons.verified_user_outlined,
                      color: _lockMemberFayda ? AppTheme.gold : AppTheme.textMuted,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _firstNameCtrl,
                  readOnly: _lockMemberName,
                  decoration: InputDecoration(
                    labelText: strings.firstName,
                    suffixIcon: _lockMemberName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _fatherNameCtrl,
                  readOnly: _lockMemberName,
                  decoration: InputDecoration(
                    labelText: strings.fatherName,
                    suffixIcon: _lockMemberName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _grandFatherCtrl,
                  readOnly: _lockMemberName,
                  decoration: InputDecoration(
                    labelText: '${strings.grandFatherName} (English)',
                    suffixIcon: _lockMemberName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(controller: _firstNameAmCtrl, decoration: const InputDecoration(labelText: 'ስም (አማርኛ)')),
                const SizedBox(height: 10),
                TextField(controller: _fatherNameAmCtrl, decoration: const InputDecoration(labelText: 'የአባት ስም (አማርኛ)')),
                const SizedBox(height: 10),
                TextField(controller: _grandFatherAmCtrl, decoration: const InputDecoration(labelText: 'የአያት ስም (አማርኛ)')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _dobCtrl,
                        readOnly: _lockMemberDob,
                        decoration: InputDecoration(
                          labelText: '${strings.dob} (Gregorian)',
                          suffixIcon: _lockMemberDob ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _dobEthCtrl,
                        decoration: const InputDecoration(labelText: 'የትውልድ ቀን (Ethiopian)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 75,
                      child: TextField(
                        controller: _ageCtrl,
                        readOnly: _lockMemberDob,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: strings.age),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(strings.gender, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(child: ChoiceChip(
                    label: Text(isAm ? 'ወንድ' : 'Male'),
                    selected: _gender == 'ወንድ',
                    onSelected: (_) => setState(() => _gender = 'ወንድ'),
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: ChoiceChip(
                    label: Text(isAm ? 'ሴት' : 'Female'),
                    selected: _gender == 'ሴት',
                    onSelected: (_) => setState(() => _gender = 'ሴት'),
                  )),
                ]),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _occupation,
                  decoration: InputDecoration(labelText: strings.occupation),
                  items: _occupationOptions
                      .map((occ) => DropdownMenuItem(value: occ, child: Text(occ)))
                      .toList(),
                  onChanged: (v) => setState(() => _occupation = v ?? _occupationOptions.first),
                ),
                const SizedBox(height: 10),
                TextField(controller: _cityAmCtrl, decoration: const InputDecoration(labelText: 'ከተማ (አማርኛ)')),
                const SizedBox(height: 8),
                TextField(controller: _cityEnCtrl, decoration: const InputDecoration(labelText: 'City (English)')),
                const SizedBox(height: 8),
                TextField(controller: _subCityAmCtrl, decoration: const InputDecoration(labelText: 'ክፍለ ከተማ (አማርኛ)')),
                const SizedBox(height: 8),
                TextField(controller: _subCityEnCtrl, decoration: const InputDecoration(labelText: 'Sub-city (English)')),
                const SizedBox(height: 8),
                TextField(controller: _woredaAmCtrl, decoration: const InputDecoration(labelText: 'ወረዳ (አማርኛ)')),
                const SizedBox(height: 8),
                TextField(controller: _woredaEnCtrl, decoration: const InputDecoration(labelText: 'Woreda (English)')),
                const SizedBox(height: 8),
                TextField(controller: _addressCtrl, decoration: InputDecoration(labelText: strings.address)),
              ],
            ),
          ),

          Step(
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
            title: Text(strings.step2Title, style: const TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(9),
                  ],
                  decoration: InputDecoration(
                    labelText: strings.phone9Digits,
                    prefixText: '+251 ',
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    if (_phoneCtrl.text.length == 9) {
                      setState(() => _otpSent = true);
                      _showMsg(
                        isAm ? 'የማረጋገጫ ኮድ ተልኳል (የሙከራ ኮድ: 123456)' : 'OTP Sent (Demo Code: 123456)',
                        isError: false,
                      );
                    } else {
                      _showMsg(isAm ? 'ባለ 9 አሃዝ ስልክ ያስገቡ' : 'Enter 9-digit phone');
                    }
                  },
                  child: Text(isAm ? 'OTP ኮድ ላክ' : 'Send OTP Code'),
                ),
                if (_otpSent) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _otpCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: isAm ? 'ባለ 6 አሃዝ OTP ያስገቡ' : 'Enter 6-Digit OTP',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          if (_otpCtrl.text.trim().length >= 4) {
                            setState(() => _otpVerified = true);
                            _showMsg(isAm ? 'ስልክ ቁጥር ተረጋግጧል ✓' : 'Phone Verified ✓', isError: false);
                          }
                        },
                        child: Text(_otpVerified ? '✓' : strings.verify),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          Step(
            isActive: _currentStep >= 2,
            state: _currentStep > 2 ? StepState.complete : StepState.indexed,
            title: Text(strings.step3Title, style: const TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _scanBeneficiaryFayda(true),
                        icon: Icon(
                          _benFaydaFrontPath != null ? Icons.check_circle : Icons.credit_card,
                          color: _benFaydaFrontPath != null ? AppTheme.success : AppTheme.gold,
                          size: 18,
                        ),
                        label: Text(
                          isAm ? 'የወራሽ ፋይዳ ፊት Scan' : 'Beneficiary Fayda Front',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _scanBeneficiaryFayda(false),
                        icon: Icon(
                          _benFaydaBackPath != null ? Icons.check_circle : Icons.flip_to_back,
                          color: _benFaydaBackPath != null ? AppTheme.success : AppTheme.gold,
                          size: 18,
                        ),
                        label: Text(
                          isAm ? 'የወራሽ ፋይዳ ጀርባ Scan' : 'Beneficiary Fayda Back',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _benFaydaCtrl,
                  readOnly: _lockBenFayda,
                  keyboardType: TextInputType.number,
                  inputFormatters: [LengthLimitingTextInputFormatter(16)],
                  decoration: InputDecoration(
                    labelText: strings.faydaFan,
                    suffixIcon: _lockBenFayda ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _benFirstCtrl,
                  readOnly: _lockBenName,
                  decoration: InputDecoration(
                    labelText: strings.firstName,
                    suffixIcon: _lockBenName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _benFatherCtrl,
                  readOnly: _lockBenName,
                  decoration: InputDecoration(
                    labelText: strings.fatherName,
                    suffixIcon: _lockBenName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _benGrandFatherCtrl,
                  readOnly: _lockBenName,
                  decoration: InputDecoration(
                    labelText: strings.grandFatherName,
                    suffixIcon: _lockBenName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(
                    controller: _benDobCtrl,
                    readOnly: _lockBenName,
                    decoration: const InputDecoration(labelText: 'የወራሽ የትውልድ ቀን'),
                  )),
                  const SizedBox(width: 8),
                  SizedBox(width: 80, child: TextField(
                    controller: _benAgeCtrl,
                    readOnly: true,
                    decoration: const InputDecoration(labelText: 'እድሜ'),
                  )),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: ChoiceChip(label: Text(isAm ? 'ወንድ' : 'Male'), selected: _benGender == 'ወንድ', onSelected: (_) => setState(() => _benGender = 'ወንድ'))),
                  const SizedBox(width: 8),
                  Expanded(child: ChoiceChip(label: Text(isAm ? 'ሴት' : 'Female'), selected: _benGender == 'ሴት', onSelected: (_) => setState(() => _benGender = 'ሴት'))),
                ]),
                const SizedBox(height: 8),
                TextField(
                  controller: _benPhoneCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(9),
                  ],
                  decoration: InputDecoration(labelText: strings.phone9Digits, prefixText: '+251 '),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _benRelation,
                  decoration: InputDecoration(labelText: strings.relationship),
                  items: _relationshipOptions
                      .map((rel) => DropdownMenuItem(value: rel, child: Text(rel)))
                      .toList(),
                  onChanged: (v) => setState(() => _benRelation = v ?? _relationshipOptions.first),
                ),
              ],
            ),
          ),

          Step(
            isActive: _currentStep >= 3,
            title: Text(strings.step4Title, style: const TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.cardNavyLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isAm
                        ? 'የባንክ ሂሳብ ቁጥር (CBE): 1000123456789\nመልሕቅ ገንዘብ ቁጠባና ብድር ኅ/ሥ/ማ'
                        : 'Bank Account (CBE): 1000123456789\nMelhik SACCO Ltd.',
                    style: const TextStyle(color: AppTheme.gold, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _regFeeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isAm ? '1. የምዝገባ ክፍያ (ብር)' : '1. Registration Fee (ETB)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _shareFeeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isAm ? '2. የዕጣ / ሼር ክፍያ (ብር)' : '2. Share Capital Payment (ETB)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _savingFeeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isAm ? '3. መደበኛ ቁጠባ (ብር)' : '3. Initial Regular Savings (ETB)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _serviceFeeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isAm ? '4. የሥራ ማስኬጃ ክፍያ (ብር)' : '4. Service / Admin Fee (ETB)',
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.emerald.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.gold),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isAm ? 'ጠቅላላ የተከፈለ ድምር (Total):' : 'Total Accounting Sum:',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Text(
                        '${fmt.format(_totalRegistrationDeposit)} ETB',
                        style: const TextStyle(
                          color: AppTheme.gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _scanReceiptScreenshot,
                  icon: const Icon(Icons.receipt_long, color: AppTheme.gold),
                  label: Text(
                    _receiptImgPath == null
                        ? (isAm ? 'የደረሰኝ Screenshot አስገባ (Auto-Fill)' : 'Upload Receipt Screenshot (Auto-Fill)')
                        : (isAm ? 'ደረሰኝ ተነቧል እና ተያይዟል ✓' : 'Receipt Scanned & Attached ✓'),
                  ),
                ),
                if (_receiptImgPath != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(File(_receiptImgPath!), height: 90, fit: BoxFit.cover),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _paymentEthDateCtrl,
                  readOnly: false,
                  decoration: InputDecoration(
                    labelText: isAm ? 'የክፍያ ቀን (በኢትዮጵያ ካሌንደር)' : 'Payment Date (Ethiopian Calendar)',
                    suffixIcon: const Icon(Icons.calendar_month, color: AppTheme.gold, size: 18),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _receiptNoCtrl,
                  decoration: InputDecoration(
                    labelText: isAm ? 'የባንክ ደረሰኝ / Transaction ቁጥር' : 'Bank Receipt / Ref No.',
                  ),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(
                    controller: _receiptPaidCtrl,
                    readOnly: _receiptPaidCtrl.text.trim().isNotEmpty,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _recalculateNetPaid(),
                    decoration: InputDecoration(labelText: isAm ? 'በደረሰኙ ላይ የታየ መጠን' : 'Receipt amount (OCR)'),
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(
                    controller: _bankChargeCtrl,
                    readOnly: _bankChargeCtrl.text.trim().isNotEmpty,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _recalculateNetPaid(),
                    decoration: InputDecoration(labelText: isAm ? 'የባንክ አገልግሎት ክፍያ' : 'Bank service charge'),
                  )),
                ]),
                const SizedBox(height: 10),
                TextField(
                  controller: _netPaidCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: isAm ? 'ክፍያው ከአገልግሎት ክፍያ በኋላ' : 'Net amount after bank charge',
                    suffixIcon: const Icon(Icons.lock_outline, color: AppTheme.gold),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: InputDecoration(labelText: strings.pin4Digits),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _confirmPinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: InputDecoration(
                    labelText: isAm ? 'ፒን (PIN) በድጋሚ ያረጋግጡ' : 'Confirm 4-Digit PIN',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
