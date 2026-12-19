import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sacco_models.dart';

class SaccoProvider extends ChangeNotifier {
  List<MemberModel> members = [];
  List<PaymentRequestModel> paymentRequests = [];
  List<LoanRequestModel> loanRequests = [];
  List<ExpenseModel> expenses = [];
  List<PolicyDocModel> policyDocs = [];
  List<PolicyDocModel> excelDocs = [];
  Map<String, List<Map<String, String>>> memberExcelActivities = {};
  Map<String, List<List<String>>> uploadedExcelTables = {};
  MemberModel? currentUser;
  bool isAmharic = true;

  SaccoProvider() {
    _initDefaultDocs();
    loadData();
  }

  void toggleLanguage() {
    isAmharic = !isAmharic;
    saveData();
  }

  void _initDefaultDocs() {
    policyDocs = [
      PolicyDocModel(key: 'bylaw', titleAm: 'የማኅበሩ መተዳደሪያ ደንብ (Society Bylaw)', titleEn: 'Society Bylaw'),
      PolicyDocModel(key: 'saving', titleAm: 'የቁጠባ አሰራር መመሪያ (Saving Policy)', titleEn: 'Saving Policy'),
      PolicyDocModel(key: 'loan', titleAm: 'የብድር አሰጣጥና አመላለስ መመሪያ (Loan Policy)', titleEn: 'Loan Policy'),
      PolicyDocModel(key: 'dividend', titleAm: 'የትርፍ ክፍፍል መመሪያ (Dividend Policy)', titleEn: 'Dividend Policy'),
      PolicyDocModel(key: 'hr', titleAm: 'የሰው ኃይል እና አስተዳደር መመሪያ (HR Policy)', titleEn: 'HR & Admin Policy'),
      PolicyDocModel(key: 'finance', titleAm: 'የፋይናንስ እና ኦዲት መመሪያ (Finance Policy)', titleEn: 'Finance & Audit Policy'),
    ];
    excelDocs = [
      PolicyDocModel(key: 'xl_members', titleAm: 'የተመዘገቡ አባላት (Registered Members)', titleEn: 'Registered Members Excel'),
      PolicyDocModel(key: 'xl_savings', titleAm: 'ቁጠባ (Savings)', titleEn: 'Savings Excel'),
      PolicyDocModel(key: 'xl_shares', titleAm: 'ዕጣ (Shares)', titleEn: 'Shares Excel'),
      PolicyDocModel(key: 'xl_loan_given', titleAm: 'የተሰጠ ብድር (Loan Given)', titleEn: 'Loan Given Excel'),
      PolicyDocModel(key: 'xl_loan_paid', titleAm: 'የተከፈለ ብድር (Loan Paid)', titleEn: 'Loan Paid Excel'),
      PolicyDocModel(key: 'xl_dividend', titleAm: 'ትርፍ ክፍፍል (Dividend)', titleEn: 'Dividend Excel'),
      PolicyDocModel(key: 'xl_general', titleAm: 'አጠቃላይ መግለጫ (General Statement Excel)', titleEn: 'General Statement Excel'),
    ];
  }

  MemberModel _defaultAdmin() => MemberModel(
        id: 'MLK/SAV/00001',
        loanAccountId: 'MLK/LOAN/00001',
        firstNameAm: 'መላክ', fatherNameAm: 'አስተዳዳሪ', grandFatherNameAm: 'ዋና',
        firstNameEn: 'Melak', fatherNameEn: 'Admin', grandFatherNameEn: 'Main',
        dobEthiopian: '01/01/1982', dobGregorian: '11/09/1989', age: 36,
        genderAm: 'ወንድ', genderEn: 'Male', faydaFan: '0000 0000 0000 0000',
        phone: '911000000', cityAm: 'አዲስ አበባ', cityEn: 'Addis Ababa',
        subCityAm: 'ለሚ ኩራ', subCityEn: 'Lemi Kura', woredaAm: '08', woredaEn: '08',
        occupation: 'የመንግስት ሰራተኛ | Government Employee', pin: '0000',
        isAdmin: true, isSuperAdmin: true, isApproved: true,
        savings: 50000.0, sharesCount: 10,
        benFirstNameAm: 'ተወካይ', benFatherNameAm: 'አንድ', benGrandFatherNameAm: 'ሁለት',
        benFirstNameEn: 'Beneficiary', benFatherNameEn: 'One', benGrandFatherNameEn: 'Two',
        benDobEthiopian: '01/01/1985', benDobGregorian: '11/09/1992', benAge: 33,
        benGenderAm: 'ሴት', benGenderEn: 'Female', benFaydaFan: '1111 1111 1111 1111',
        benPhone: '911111111', benCityAm: 'አዲስ አበባ', benCityEn: 'Addis Ababa',
        benSubCityAm: 'ለሚ ኩራ', benSubCityEn: 'Lemi Kura', benWoredaAm: '08', benWoredaEn: '08',
        benRelationship: 'ባለቤት | Spouse',
      );

  MemberModel _defaultDemoMember() => MemberModel(
        id: 'MLK/SAV/00002',
        loanAccountId: 'MLK/LOAN/00002',
        firstNameAm: 'አበበ', fatherNameAm: 'ከበደ', grandFatherNameAm: 'ተሰማ',
        firstNameEn: 'Abebe', fatherNameEn: 'Kebede', grandFatherNameEn: 'Tesema',
        dobEthiopian: '12/05/1986', dobGregorian: '20/01/1994', age: 32,
        genderAm: 'ወንድ', genderEn: 'Male', faydaFan: '2222 3333 4444 5555',
        phone: '911123456', cityAm: 'አዲስ አበባ', cityEn: 'Addis Ababa',
        subCityAm: 'ቦሌ', subCityEn: 'Bole', woredaAm: '03', woredaEn: '03',
        occupation: 'የግል ድርጅት ሰራተኛ | Private Org Employee', pin: '1234',
        isAdmin: false, isSuperAdmin: false, isApproved: true,
        savings: 15000.0, sharesCount: 5,
        benFirstNameAm: 'ትዕግስት', benFatherNameAm: 'አበበ', benGrandFatherNameAm: 'ከበደ',
        benFirstNameEn: 'Tigist', benFatherNameEn: 'Abebe', benGrandFatherNameEn: 'Kebede',
        benDobEthiopian: '05/08/1990', benDobGregorian: '13/04/1998', benAge: 28,
        benGenderAm: 'ሴት', benGenderEn: 'Female', benFaydaFan: '6666 7777 8888 9999',
        benPhone: '933000000', benCityAm: 'አዲስ አበባ', benCityEn: 'Addis Ababa',
        benSubCityAm: 'ቦሌ', benSubCityEn: 'Bole', benWoredaAm: '03', benWoredaEn: '03',
        benRelationship: 'ባለቤት | Spouse',
      );

  double get totalSocietySavings => members.where((m) => m.isApproved).fold(0.0, (sum, m) => sum + m.savings);
  double get totalSocietyShares => members.where((m) => m.isApproved).fold(0.0, (sum, m) => sum + m.shareValue);
  double get totalLoanInterestIncome => loanRequests.where((l) => l.isApproved).fold(0.0, (sum, l) => sum + l.totalInterest);
  double get totalSocietyLoansDisbursed => loanRequests.where((l) => l.isApproved).fold(0.0, (sum, l) => sum + l.amount);
  double get totalSocietyIncome => totalSocietySavings + totalSocietyShares + totalLoanInterestIncome;
  double get totalSocietyExpenses => expenses.fold(0.0, (sum, e) => sum + e.amount);
  double get totalSocietyCapital => totalSocietyIncome - totalSocietyExpenses;

  String nextSavingId() => 'MLK/SAV/${(members.length + 1).toString().padLeft(5, '0')}';
  String nextLoanId() => 'MLK/LOAN/${(members.length + 1).toString().padLeft(5, '0')}';

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    isAmharic = prefs.getBool('melhik_is_amharic') ?? true;
    try {
      final mStr = prefs.getString('melhik_members');
      if (mStr != null) {
        members = (jsonDecode(mStr) as List).map((e) => MemberModel.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (_) {
      members = [];
    }
    members.removeWhere((m) => m.id == 'MLK/SAV/00001' || m.id == 'MLK/SAV/00002' || m.id == 'MS-0001' || m.id == 'MS-0002');
    members.insert(0, _defaultAdmin());
    members.insert(1, _defaultDemoMember());
    await saveData();

    try {
      final pStr = prefs.getString('melhik_payments');
      if (pStr != null) paymentRequests = (jsonDecode(pStr) as List).map((e) => PaymentRequestModel.fromJson(e as Map<String, dynamic>)).toList();
      final lStr = prefs.getString('melhik_loans');
      if (lStr != null) loanRequests = (jsonDecode(lStr) as List).map((e) => LoanRequestModel.fromJson(e as Map<String, dynamic>)).toList();
      final eStr = prefs.getString('melhik_expenses');
      if (eStr != null) expenses = (jsonDecode(eStr) as List).map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>)).toList();
      final docStr = prefs.getString('melhik_policies');
      if (docStr != null) policyDocs = (jsonDecode(docStr) as List).map((e) => PolicyDocModel.fromJson(e as Map<String, dynamic>)).toList();
      final xlStr = prefs.getString('melhik_excels');
      if (xlStr != null) excelDocs = (jsonDecode(xlStr) as List).map((e) => PolicyDocModel.fromJson(e as Map<String, dynamic>)).toList();
      final actStr = prefs.getString('melhik_xl_activities');
      if (actStr != null) {
        final decoded = jsonDecode(actStr) as Map<String, dynamic>;
        memberExcelActivities = decoded.map((k, v) => MapEntry(k, (v as List).map((item) => Map<String, String>.from(item as Map)).toList()));
      }
      final tblStr = prefs.getString('melhik_xl_tables');
      if (tblStr != null) {
        final decoded = jsonDecode(tblStr) as Map<String, dynamic>;
        uploadedExcelTables = decoded.map((k, v) => MapEntry(k, (v as List).map((row) => List<String>.from(row as List)).toList()));
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('melhik_is_amharic', isAmharic);
    await prefs.setString('melhik_members', jsonEncode(members.map((e) => e.toJson()).toList()));
    await prefs.setString('melhik_payments', jsonEncode(paymentRequests.map((e) => e.toJson()).toList()));
    await prefs.setString('melhik_loans', jsonEncode(loanRequests.map((e) => e.toJson()).toList()));
    await prefs.setString('melhik_expenses', jsonEncode(expenses.map((e) => e.toJson()).toList()));
    await prefs.setString('melhik_policies', jsonEncode(policyDocs.map((e) => e.toJson()).toList()));
    await prefs.setString('melhik_excels', jsonEncode(excelDocs.map((e) => e.toJson()).toList()));
    await prefs.setString('melhik_xl_activities', jsonEncode(memberExcelActivities));
    await prefs.setString('melhik_xl_tables', jsonEncode(uploadedExcelTables));
    notifyListeners();
  }

  String _last9Digits(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 9 ? digits.substring(digits.length - 9) : digits;
  }

  String? login(String idOrPhone, String pin) {
    if (!members.any((m) => m.id == 'MLK/SAV/00001')) members.insert(0, _defaultAdmin());
    if (!members.any((m) => m.id == 'MLK/SAV/00002')) members.insert(1, _defaultDemoMember());
    final inputRaw = idOrPhone.trim().toLowerCase();
    final input9 = _last9Digits(idOrPhone);
    final inputPin = pin.trim();
    for (final m in members) {
      final matchId = m.id.trim().toLowerCase() == inputRaw || m.loanAccountId.trim().toLowerCase() == inputRaw;
      final matchPhone = input9.length == 9 && _last9Digits(m.phone) == input9;
      if ((matchId || matchPhone) && m.pin.trim() == inputPin) {
        if (!m.isApproved) {
return isAmharic ? 'አባልነትዎ ገና በአስተዳዳሪ አልጸደቀም።' : 'Your membership is pending admin approval.';
}
currentUser = m;
notifyListeners();
return null;
}
}
return isAmharic ? 'የተሳሳተ ስልክ ቁጥር ወይም PIN አስገብተዋል።' : 'Invalid Phone Number or PIN.';
}
Future changePin(String oldPin, String newPin) async {
final user = currentUser;
if (user == null || user.pin != oldPin.trim() || newPin.trim().length != 4) return false;
user.pin = newPin.trim();
final idx = members.indexWhere((m) => m.id == user.id);
if (idx != -1) members[idx].pin = newPin.trim();
await saveData();
return true;
}
void logout() {
currentUser = null;
notifyListeners();
}
Future registerMember(MemberModel newMember) async {
members.add(newMember);
await saveData();
}
Future approveMember(String memberId) async {
final idx = members.indexWhere((m) => m.id == memberId);
if (idx != -1) {
members[idx].isApproved = true;
await saveData();
}
}
Future updateMember(MemberModel updated) async {
final idx = members.indexWhere((m) => m.id == updated.id);
if (idx != -1) {
members[idx] = updated;
if (currentUser?.id == updated.id) {
currentUser = updated;
}
await saveData();
}
}
Future submitPayment(PaymentRequestModel req) async {
paymentRequests.add(req);
await saveData();
}
Future approvePayment(String reqId) async {
final idx = paymentRequests.indexWhere((p) => p.id == reqId);
if (idx != -1 && !paymentRequests[idx].isApproved) {
final req = paymentRequests[idx];
req.isApproved = true;
final mIdx = members.indexWhere((m) => m.id == req.memberId);
if (mIdx != -1) {
final effectiveAmount = req.netAmount;
if (req.type.contains('ቁጠባ') || req.type.contains('Saving')) {
members[mIdx].savings += effectiveAmount;
} else if (req.type.contains('እጣ') || req.type.contains('Share')) {
members[mIdx].sharesCount += (effectiveAmount ~/ 1000);
} else if (req.type.contains('ብድር') || req.type.contains('Loan')) {
members[mIdx].loanPaid += effectiveAmount;
}
}
await saveData();
}
}
Map<String, double> calculateLoan(double principal, int months, [double annualRate = 12.0]) {
if (principal <= 0 || months <= 0) return {'monthlyPayment': 0.0, 'totalInterest': 0.0, 'totalReturn': 0.0};
final monthlyRate = (annualRate / 100.0) / 12.0;
double balance = principal, totalInterest = 0.0;
final principalPerMonth = principal / months;
for (int i = 0; i < months; i++) {
totalInterest += balance * monthlyRate;
balance -= principalPerMonth;
}
final totalReturn = principal + totalInterest;
return {'monthlyPayment': totalReturn / months, 'totalInterest': totalInterest, 'totalReturn': totalReturn};
}
Future submitLoanRequest({
required String loanType,
required double interestRate,
required double amount,
required int months,
required String purpose,
required String guarantorId,
}) async {
final user = currentUser;
if (user == null) return;
final calc = calculateLoan(amount, months, interestRate);
final isSocietyGuarantor = members.any((m) => m.id.toUpperCase() == guarantorId.toUpperCase());
loanRequests.add(LoanRequestModel(
id: 'LN-${DateTime.now().millisecondsSinceEpoch}',
memberId: user.id,
loanAccountId: user.loanAccountId,
memberName: user.fullNameAm.isNotEmpty ? user.fullNameAm : user.fullNameEn,
loanType: loanType,
interestRate: interestRate,
amount: amount,
months: months,
monthlyPayment: calc['monthlyPayment'] ?? 0.0,
totalInterest: calc['totalInterest'] ?? 0.0,
totalReturn: calc['totalReturn'] ?? amount,
purpose: purpose,
guarantorId: guarantorId,
guarantorStatus: isSocietyGuarantor ? 'pending' : 'approved',
date: DateTime.now().toString().split(' ')[0],
isApproved: false,
));
await saveData();
}
Future respondToGuarantorRequest(String loanId, bool accept) async {
final idx = loanRequests.indexWhere((l) => l.id == loanId);
if (idx != -1) {
loanRequests[idx].guarantorStatus = accept ? 'approved' : 'rejected';
await saveData();
}
}
Future approveLoan(String loanId) async {
final idx = loanRequests.indexWhere((l) => l.id == loanId);
if (idx != -1 && !loanRequests[idx].isApproved) {
loanRequests[idx].isApproved = true;
final mIdx = members.indexWhere((m) => m.id == loanRequests[idx].memberId);
if (mIdx != -1) members[mIdx].loanTaken += loanRequests[idx].totalReturn;
await saveData();
}
}
Future addExpense(ExpenseModel exp) async {
expenses.add(exp);
await saveData();
}
Future updatePolicy(String key, String path, String name) async {
final idx = policyDocs.indexWhere((d) => d.key == key);
if (idx != -1) {
policyDocs[idx].filePath = path;
policyDocs[idx].fileName = name;
await saveData();
}
}
Future updateExcelDoc(String key, String path, String name) async {
final idx = excelDocs.indexWhere((d) => d.key == key);
if (idx != -1) {
excelDocs[idx].filePath = path;
excelDocs[idx].fileName = name;
try {
final content = await File(path).readAsString();
final lines = content.split(RegExp(r'\r?\n')).where((l) => l.trim().isNotEmpty).toList();
final List<List> tableRows = [];
if (lines.isNotEmpty) {
final List headers = lines.first.split(',').map((h) => h.trim().replaceAll('"', '')).toList();
tableRows.add(headers);
for (int i = 1; i < lines.length; i++) {
final List cols = lines[i].split(',').map((c) => c.trim().replaceAll('"', '')).toList();
if (cols.isEmpty) continue;
tableRows.add(cols);
final memberId = cols[0].toUpperCase();
if (memberId.startsWith('MLK/')) {
final rowMap = <String, String>{
'category': excelDocs[idx].titleAm,
'date': DateTime.now().toString().split(' ')[0],
};
for (int c = 0; c < headers.length && c < cols.length; c++) {
rowMap[headers[c]] = cols[c];
}
memberExcelActivities.putIfAbsent(memberId, () => []);
memberExcelActivities[memberId]!.add(rowMap);
final mIdx = members.indexWhere((m) => m.id.toUpperCase() == memberId || m.loanAccountId.toUpperCase() == memberId);
if (mIdx != -1 && cols.length > 1) {
final val = double.tryParse(cols.last) ?? 0.0;
if (key == 'xl_savings' && val > 0) members[mIdx].savings = val;
if (key == 'xl_shares' && val > 0) members[mIdx].sharesCount = val.toInt();
if (key == 'xl_loan_given' && val > 0) members[mIdx].loanTaken = val;
if (key == 'xl_loan_paid' && val > 0) members[mIdx].loanPaid = val;
if (key == 'xl_dividend' && val > 0) members[mIdx].dividend = val;
}
}
}
}
        uploadedExcelTables[key] = tableRows.map((r) => List<String>.from(r)).toList();

} catch (_) {}
await saveData();
}
}
}
