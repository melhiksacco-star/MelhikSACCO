import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sacco_models.dart';

class SaccoProvider extends ChangeNotifier {
  bool isAmharic = true;
  MemberModel? currentUser;

  List<MemberModel> members = [];
  List<PaymentRequestModel> paymentRequests = [];
  List<LoanRequestModel> loanRequests = [];
  List<ExpenseModel> expenses = [];
  List<PolicyDocModel> policyDocs = [];
  final List<Map<String, dynamic>> memberChangeLogs = [];

  SaccoProvider() {
    _initData();
  }

  void toggleLanguage() {
    isAmharic = !isAmharic;
    _saveToStorage();
    notifyListeners();
  }

  Future<void> _initData() async {
    final prefs = await SharedPreferences.getInstance();
    isAmharic = prefs.getBool('isAmharic') ?? true;

    final membersJson = prefs.getString('members');
    if (membersJson != null) {
      final List decoded = jsonDecode(membersJson);
      members = decoded.map((e) => MemberModel.fromJson(e)).toList();
    } else {
      _seedInitialData();
    }

    // One-time compatibility migration: if an older installation has admin
    // accounts but no Super Admin flag, promote the first admin account.
    if (members.isNotEmpty && !members.any((m) => m.isSuperAdmin)) {
      final firstAdmin = members.indexWhere((m) => m.isAdmin);
      if (firstAdmin != -1) members[firstAdmin].isSuperAdmin = true;
    }

    final paymentsJson = prefs.getString('paymentRequests');
    if (paymentsJson != null) {
      final List decoded = jsonDecode(paymentsJson);
      paymentRequests = decoded.map((e) => PaymentRequestModel.fromJson(e)).toList();
    }

    final loansJson = prefs.getString('loanRequests');
    if (loansJson != null) {
      final List decoded = jsonDecode(loansJson);
      loanRequests = decoded.map((e) => LoanRequestModel.fromJson(e)).toList();
    }

    final expensesJson = prefs.getString('expenses');
    if (expensesJson != null) {
      final List decoded = jsonDecode(expensesJson);
      expenses = decoded.map((e) => ExpenseModel.fromJson(e)).toList();
    }

    final logsJson = prefs.getString('memberChangeLogs');
    if (logsJson != null) {
      final List decodedLogs = jsonDecode(logsJson);
      memberChangeLogs
        ..clear()
        ..addAll(decodedLogs.map((e) => Map<String, dynamic>.from(e)));
    }

    final docsJson = prefs.getString('policyDocs');
    if (docsJson != null) {
      final List decoded = jsonDecode(docsJson);
      policyDocs = decoded.map((e) => PolicyDocModel.fromJson(e)).toList();
    } else {
      _seedPolicyDocs();
    }

    notifyListeners();
  }

  void _seedInitialData() {
    members = [
      MemberModel(
        id: 'MS-0001',
        firstName: 'አስተዳዳሪ',
        fatherName: 'መልሕቅ',
        grandFatherName: 'ዋና',
        faydaFan: '1000200030004001',
        phone: '911000000',
        dob: '01/Jan/1988',
        age: 38,
        gender: 'ወንድ',
        address: 'አዲስ አበባ፣ ቦሌ',
        occupation: 'የግል ድርጅት ሠራተኛ',
        pin: '0000',
        isAdmin: true,
        isSuperAdmin: true,
        isApproved: true,
        benFirstName: 'ሰላም',
        benFatherName: 'ታደሰ',
        benGrandFatherName: 'በላይ',
        benFaydaFan: '1000200030004002',
        benPhone: '911223344',
        benRelationship: 'የትዳር አጋር',
        savings: 50000.0,
        sharesCount: 20,
        dividend: 2500.0,
      ),
      MemberModel(
        id: 'MS-0002',
        firstName: 'አበበ',
        fatherName: 'ከበደ',
        grandFatherName: 'ወልዴ',
        faydaFan: '2000300040005001',
        phone: '911123456',
        dob: '15/May/1992',
        age: 34,
        gender: 'ወንድ',
        address: 'አዲስ አበባ፣ የካ',
        occupation: 'የመንግሥት ሠራተኛ',
        pin: '1234',
        isAdmin: false,
        isApproved: true,
        benFirstName: 'ትዕግስት',
        benFatherName: 'ከበደ',
        benGrandFatherName: 'ወልዴ',
        benFaydaFan: '2000300040005002',
        benPhone: '912345678',
        benRelationship: 'እናት',
        savings: 25000.0,
        sharesCount: 10,
        loanTaken: 30000.0,
        loanPaid: 10000.0,
        dividend: 1200.0,
      ),
    ];
    _saveToStorage();
  }

  void _seedPolicyDocs() {
    policyDocs = [
      PolicyDocModel(
        key: 'bylaw',
        titleAm: 'የማኅበሩ መተዳደሪያ ደንብ (Bylaw)',
        titleEn: 'Cooperative Bylaw',
      ),
      PolicyDocModel(
        key: 'saving_policy',
        titleAm: 'የቁጠባ አሰራር መመሪያ',
        titleEn: 'Savings Policy & Guidelines',
      ),
      PolicyDocModel(
        key: 'loan_policy',
        titleAm: 'የብድር አሰጣጥ እና አመላለስ መመሪያ',
        titleEn: 'Loan & Credit Policy',
      ),
      PolicyDocModel(
        key: 'dividend_policy',
        titleAm: 'የትርፍ ክፍፍል (Dividend) መመሪያ',
        titleEn: 'Dividend Distribution Policy',
      ),
      PolicyDocModel(
        key: 'hr_admin_policy',
        titleAm: 'የሰው ኃይል እና አስተዳደር መመሪያ',
        titleEn: 'HR & Administration Policy',
      ),
      PolicyDocModel(
        key: 'finance_audit_policy',
        titleAm: 'የፋይናንስ እና ኦዲት መመሪያ',
        titleEn: 'Finance & Audit Policy',
      ),
    ];
    _saveToStorage();
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAmharic', isAmharic);
    await prefs.setString('members', jsonEncode(members.map((e) => e.toJson()).toList()));
    await prefs.setString('paymentRequests', jsonEncode(paymentRequests.map((e) => e.toJson()).toList()));
    await prefs.setString('loanRequests', jsonEncode(loanRequests.map((e) => e.toJson()).toList()));
    await prefs.setString('expenses', jsonEncode(expenses.map((e) => e.toJson()).toList()));
    await prefs.setString('policyDocs', jsonEncode(policyDocs.map((e) => e.toJson()).toList()));
    await prefs.setString('memberChangeLogs', jsonEncode(memberChangeLogs));
  }

  String? login(String phone, String pin) {
    final cleanPhone = phone.trim();
    final idx = members.indexWhere((m) => m.phone == cleanPhone && m.pin == pin.trim());
    if (idx == -1) {
      return isAmharic
          ? 'የተሳሳተ ስልክ ቁጥር ወይም ፒን (PIN) አስገብተዋል!'
          : 'Invalid phone number or PIN!';
    }
    if (!members[idx].isApproved) {
      return isAmharic
          ? 'አባልነትዎ ገና በአስተዳዳሪ አልጸደቀም። እባክዎ ትንሽ ይጠብቁ።'
          : 'Your membership is pending admin approval.';
    }
    currentUser = members[idx];
    notifyListeners();
    return null;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  String generateNextMemberId() {
    final nextNum = members.length + 1;
    return 'MS-${nextNum.toString().padLeft(4, '0')}';
  }

  void registerMember(MemberModel newMember, {List<PaymentRequestModel> initialPayments = const []}) {
    members.add(newMember);
    for (final p in initialPayments) {
      paymentRequests.insert(0, p);
    }
    _saveToStorage();
    notifyListeners();
  }

  void submitPaymentRequest({
    required String type,
    required double amount,
    required String receiptNo,
    String? receiptImagePath,
    String? customDate,
  }) {
    if (currentUser == null) return;
    final req = PaymentRequestModel(
      id: 'PAY-${DateTime.now().millisecondsSinceEpoch}',
      memberId: currentUser!.id,
      memberName: currentUser!.fullName,
      type: type,
      amount: amount,
      receiptNo: receiptNo,
      date: customDate ?? DateFormat('dd/MMM/yyyy').format(DateTime.now()),
      receiptImagePath: receiptImagePath,
      isApproved: false,
    );
    paymentRequests.insert(0, req);
    _saveToStorage();
    notifyListeners();
  }

  void approvePayment(String paymentId) {
    final pIdx = paymentRequests.indexWhere((p) => p.id == paymentId);
    if (pIdx == -1 || paymentRequests[pIdx].isApproved) return;

    final req = paymentRequests[pIdx];
    req.isApproved = true;

    final mIdx = members.indexWhere((m) => m.id == req.memberId);
    if (mIdx != -1) {
      final member = members[mIdx];
      if (req.type == 'savings') {
        member.savings += req.amount;
      } else if (req.type == 'shares') {
        member.sharesCount += (req.amount ~/ 1000);
      } else if (req.type == 'loan_repay') {
        member.loanPaid += req.amount;
      } else if (req.type == 'registration' || req.type == 'service_fee') {
        member.isApproved = true;
      }
      if (currentUser?.id == member.id) {
        currentUser = member;
      }
    }
    _saveToStorage();
    notifyListeners();
  }

  Map<String, double> calculateLoan(double amount, int months, {double annualRate = 0.12}) {
    final totalInterest = amount * annualRate * (months / 12.0);
    final totalReturn = amount + totalInterest;
    final monthlyPayment = totalReturn / months;
    return {
      'monthlyPayment': monthlyPayment,
      'totalInterest': totalInterest,
      'totalReturn': totalReturn,
    };
  }

  void submitLoanRequest({
    required String loanType,
    required double amount,
    required int months,
    required String purpose,
    required String guarantorId,
  }) {
    if (currentUser == null) return;
    final calc = calculateLoan(amount, months);
    final req = LoanRequestModel(
      id: 'LN-${DateTime.now().millisecondsSinceEpoch}',
      memberId: currentUser!.id,
      memberName: currentUser!.fullName,
      loanType: loanType,
      amount: amount,
      months: months,
      monthlyPayment: calc['monthlyPayment']!,
      totalInterest: calc['totalInterest']!,
      totalReturn: calc['totalReturn']!,
      purpose: purpose,
      guarantorId: guarantorId,
      date: DateFormat('dd/MMM/yyyy').format(DateTime.now()),
      isApproved: false,
    );
    loanRequests.insert(0, req);
    _saveToStorage();
    notifyListeners();
  }

  void approveLoan(String loanId) {
    final lIdx = loanRequests.indexWhere((l) => l.id == loanId);
    if (lIdx == -1 || loanRequests[lIdx].isApproved) return;

    final req = loanRequests[lIdx];
    req.isApproved = true;

    final mIdx = members.indexWhere((m) => m.id == req.memberId);
    if (mIdx != -1) {
      members[mIdx].loanTaken += req.totalReturn;
      if (currentUser?.id == members[mIdx].id) {
        currentUser = members[mIdx];
      }
    }
    _saveToStorage();
    notifyListeners();
  }

  /// Only the signed-in Super Admin may edit member records.
  /// A before/after snapshot is stored for audit purposes.
  bool updateMemberAsSuperAdmin(MemberModel updated) {
    if (currentUser?.isSuperAdmin != true) return false;
    final idx = members.indexWhere((m) => m.id == updated.id);
    if (idx == -1) return false;

    final previous = members[idx].toJson();
    // Preserve account permissions and financial balances; this form edits
    // identity/contact/beneficiary details only.
    updated.isAdmin = members[idx].isAdmin;
    updated.isSuperAdmin = members[idx].isSuperAdmin;
    updated.isApproved = members[idx].isApproved;
    updated.pin = members[idx].pin;
    updated.savings = members[idx].savings;
    updated.sharesCount = members[idx].sharesCount;
    updated.loanTaken = members[idx].loanTaken;
    updated.loanPaid = members[idx].loanPaid;
    updated.dividend = members[idx].dividend;

    members[idx] = updated;
    memberChangeLogs.insert(0, {
      'memberId': updated.id,
      'memberNameBefore': '${previous['firstName']} ${previous['fatherName']} ${previous['grandFatherName']}',
      'memberNameAfter': updated.fullName,
      'adminId': currentUser!.id,
      'adminName': currentUser!.fullName,
      'changedAt': DateTime.now().toIso8601String(),
      'before': previous,
      'after': updated.toJson(),
    });
    if (currentUser?.id == updated.id) currentUser = updated;
    _saveToStorage();
    notifyListeners();
    return true;
  }

  void approveMember(String memberId) {
    final idx = members.indexWhere((m) => m.id == memberId);
    if (idx != -1) {
      members[idx].isApproved = true;
      _saveToStorage();
      notifyListeners();
    }
  }

  void addExpense(String reason, double amount, String spentBy) {
    expenses.insert(
      0,
      ExpenseModel(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        reason: reason,
        amount: amount,
        spentBy: spentBy,
        date: DateFormat('dd/MMM/yyyy').format(DateTime.now()),
      ),
    );
    _saveToStorage();
    notifyListeners();
  }

  void updatePolicyDoc(String key, String filePath, String fileName) {
    final idx = policyDocs.indexWhere((d) => d.key == key);
    if (idx != -1) {
      policyDocs[idx].filePath = filePath;
      policyDocs[idx].fileName = fileName;
      _saveToStorage();
      notifyListeners();
    }
  }

  double get totalSaccoSavings => members.fold(0.0, (sum, m) => sum + m.savings);
  double get totalSaccoSharesValue => members.fold(0.0, (sum, m) => sum + m.shareValue);
  double get totalActiveLoans => members.fold(0.0, (sum, m) => sum + m.remainingLoan);
  double get totalExpensesAmount => expenses.fold(0.0, (sum, e) => sum + e.amount);
}
