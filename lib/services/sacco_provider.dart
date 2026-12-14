import 'dart:convert';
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
      PolicyDocModel(key: 'bylaw', titleAm: 'መተዳደሪያ ደንብ (Bylaw)', titleEn: 'Bylaw'),
      PolicyDocModel(key: 'saving', titleAm: 'የቁጠባ መመሪያ (Saving Policy)', titleEn: 'Saving Policy'),
      PolicyDocModel(key: 'loan', titleAm: 'የብድር መመሪያ (Loan Policy)', titleEn: 'Loan Policy'),
    ];
    excelDocs = [
      PolicyDocModel(key: 'xlsm_members', titleAm: 'የተመዘገቡ አባላት መዝገብ (Registered Members XLSM)', titleEn: 'Registered Members XLSM'),
      PolicyDocModel(key: 'xlsm_savings', titleAm: 'የቁጠባና እጣ መዝገብ (Savings & Shares XLSM)', titleEn: 'Savings & Shares XLSM'),
      PolicyDocModel(key: 'xlsm_loans', titleAm: 'የብድር መዝገብ (Loan Records XLSM)', titleEn: 'Loan Records XLSM'),
      PolicyDocModel(key: 'xlsm_finance', titleAm: 'አጠቃላይ የሂሳብ ሚዛን (General Ledger XLSM)', titleEn: 'General Ledger XLSM'),
    ];
  }

  double get totalSocietySavings => members.where((m) => m.isApproved).fold(0.0, (sum, m) => sum + m.savings);
  double get totalSocietyShares => members.where((m) => m.isApproved).fold(0.0, (sum, m) => sum + m.shareValue);
  double get totalSocietyExpenses => expenses.fold(0.0, (sum, e) => sum + e.amount);
  double get totalSocietyCapital => (totalSocietySavings + totalSocietyShares) - totalSocietyExpenses;

  String get bylawPdfName => policyDocs.firstWhere((d) => d.key == 'bylaw').fileName ?? '';
  String get policy1PdfName => policyDocs.firstWhere((d) => d.key == 'saving').fileName ?? '';
  String get policy2PdfName => policyDocs.firstWhere((d) => d.key == 'loan').fileName ?? '';

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    isAmharic = prefs.getBool('melhik_is_amharic') ?? true;

    final mStr = prefs.getString('melhik_members');
    if (mStr != null) {
      members = (jsonDecode(mStr) as List).map((e) => MemberModel.fromJson(e)).toList();
    } else {
      members.add(MemberModel(
        id: 'MS-0001',
        firstNameAm: 'መላክ', fatherNameAm: 'አስተዳዳሪ', grandFatherNameAm: 'ዋና',
        firstNameEn: 'Melak', fatherNameEn: 'Admin', grandFatherNameEn: 'Main',
        dobEthiopian: '01/01/1982', dobGregorian: '11/09/1989', age: 36,
        genderAm: 'ወንድ', genderEn: 'Male', faydaFan: '0000 0000 0000 0000',
        phone: '0911000000', cityAm: 'አዲስ አበባ', cityEn: 'Addis Ababa',
        subCityAm: 'ለሚ ኩራ', subCityEn: 'Lemi Kura', woredaAm: '08', woredaEn: '08',
        occupation: 'የመንግስት ሰራተኛ | Government Employee', pin: '1234',
        isAdmin: true, isSuperAdmin: true, isApproved: true,
        benFirstNameAm: 'ተወካይ', benFatherNameAm: 'አንድ', benGrandFatherNameAm: 'ሁለት',
        benFirstNameEn: 'Beneficiary', benFatherNameEn: 'One', benGrandFatherNameEn: 'Two',
        benDobEthiopian: '01/01/1985', benDobGregorian: '11/09/1992', benAge: 33,
        benGenderAm: 'ሴት', benGenderEn: 'Female', benFaydaFan: '1111 1111 1111 1111',
        benPhone: '0911111111', benCityAm: 'አዲስ አበባ', benCityEn: 'Addis Ababa',
        benSubCityAm: 'ለሚ ኩራ', benSubCityEn: 'Lemi Kura', benWoredaAm: '08', benWoredaEn: '08',
        benRelationship: 'ባለቤት | Spouse',
      ));
      await saveData();
    }

    final pStr = prefs.getString('melhik_payments');
    if (pStr != null) paymentRequests = (jsonDecode(pStr) as List).map((e) => PaymentRequestModel.fromJson(e)).toList();

    final lStr = prefs.getString('melhik_loans');
    if (lStr != null) loanRequests = (jsonDecode(lStr) as List).map((e) => LoanRequestModel.fromJson(e)).toList();

    final eStr = prefs.getString('melhik_expenses');
    if (eStr != null) expenses = (jsonDecode(eStr) as List).map((e) => ExpenseModel.fromJson(e)).toList();

    final docStr = prefs.getString('melhik_policies');
    if (docStr != null) policyDocs = (jsonDecode(docStr) as List).map((e) => PolicyDocModel.fromJson(e)).toList();

    final xlStr = prefs.getString('melhik_excels');
    if (xlStr != null) excelDocs = (jsonDecode(xlStr) as List).map((e) => PolicyDocModel.fromJson(e)).toList();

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
    notifyListeners();
  }

  String? login(String idOrPhone, String pin) {
    try {
      final user = members.firstWhere(
        (m) => (m.id.toLowerCase() == idOrPhone.trim().toLowerCase() || m.phone == idOrPhone.trim()) && m.pin == pin.trim(),
      );
      if (!user.isApproved) return isAmharic ? 'አባልነትዎ ገና በአስተዳዳሪ አልጸደቀም።' : 'Your membership is pending admin approval.';
      currentUser = user;
      notifyListeners();
      return null;
    } catch (_) {
      return isAmharic ? 'የተሳሳተ መለያ ቁጥር ወይም PIN አስገብተዋል።' : 'Invalid Member ID/Phone or PIN.';
    }
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  Future<void> registerMember(MemberModel newMember) async {
    members.add(newMember);
    await saveData();
  }

  Future<void> approveMember(String memberId) async {
    final idx = members.indexWhere((m) => m.id == memberId);
    if (idx != -1) {
      members[idx].isApproved = true;
      await saveData();
    }
  }

  Future<void> submitPayment(PaymentRequestModel req) async {
    paymentRequests.add(req);
    await saveData();
  }

  Future<void> approvePayment(String reqId) async {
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

  Future<void> submitLoanRequest({required String loanType, required double amount, required int months, required String purpose, required String guarantorId}) async {
    final user = currentUser;
    if (user == null) return;
    final calc = calculateLoan(amount, months);
    loanRequests.add(LoanRequestModel(
      id: 'LN-${DateTime.now().millisecondsSinceEpoch}',
      memberId: user.id,
      memberName: user.fullNameAm.isNotEmpty ? user.fullNameAm : user.fullNameEn,
      loanType: loanType, amount: amount, months: months,
      monthlyPayment: calc['monthlyPayment'] ?? 0.0,
      totalInterest: calc['totalInterest'] ?? 0.0,
      totalReturn: calc['totalReturn'] ?? amount,
      purpose: purpose, guarantorId: guarantorId,
      date: DateTime.now().toString().split(' ')[0], isApproved: false,
    ));
    await saveData();
  }

  Future<void> approveLoan(String loanId) async {
    final idx = loanRequests.indexWhere((l) => l.id == loanId);
    if (idx != -1 && !loanRequests[idx].isApproved) {
      loanRequests[idx].isApproved = true;
      final mIdx = members.indexWhere((m) => m.id == loanRequests[idx].memberId);
      if (mIdx != -1) members[mIdx].loanTaken += loanRequests[idx].totalReturn;
      await saveData();
    }
  }

  Future<void> addExpense(ExpenseModel exp) async {
    expenses.add(exp);
    await saveData();
  }

  Future<void> updatePolicy(String key, String path, String name) async {
    final idx = policyDocs.indexWhere((d) => d.key == key);
    if (idx != -1) {
      policyDocs[idx].filePath = path;
      policyDocs[idx].fileName = name;
      await saveData();
    }
  }

  Future<void> updateExcelDoc(String key, String path, String name) async {
    final idx = excelDocs.indexWhere((d) => d.key == key);
    if (idx != -1) {
      excelDocs[idx].filePath = path;
      excelDocs[idx].fileName = name;
      await saveData();
    }
  }
}
