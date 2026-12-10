class MemberModel {
  String id;
  // የአባል መረጃ - ከፋይዳ ፊት ለፊት (Locked)
  String firstNameAm, fatherNameAm, grandFatherNameAm;
  String firstNameEn, fatherNameEn, grandFatherNameEn;
  String dobEthiopian, dobGregorian;
  int age;
  String genderAm, genderEn;
  String faydaFan;
  String? photoPath;

  // የአባል መረጃ - ከፋይዳ ጀርባ (Locked)
  String phone;
  String cityAm, cityEn;
  String subCityAm, subCityEn;
  String woredaAm, woredaEn;

  // በአባሉ የሚሞላ (Editable)
  String occupation; // የመንግስት ሰራተኛ፣ የግል ድርጅት ሰራተኛ፣ የግል ሥራ
  String pin;
  bool isAdmin, isSuperAdmin, isApproved;

  // የወራሽ መረጃ - ከፋይዳ ፊትና ጀርባ (Locked)
  String benFirstNameAm, benFatherNameAm, benGrandFatherNameAm;
  String benFirstNameEn, benFatherNameEn, benGrandFatherNameEn;
  String benDobEthiopian, benDobGregorian;
  int benAge;
  String benGenderAm, benGenderEn;
  String benFaydaFan;
  String? benPhotoPath;
  String benPhone;
  String benCityAm, benCityEn;
  String benSubCityAm, benSubCityEn;
  String benWoredaAm, benWoredaEn;
  String benRelationship; // ወደላይ፣ ወደታችና ወደጎን ያሉ ቤተሰቦች

  // የሂሳብ መረጃዎች
  double savings, loanTaken, loanPaid, dividend;
  int sharesCount;

  MemberModel({
    required this.id,
    required this.firstNameAm, required this.fatherNameAm, required this.grandFatherNameAm,
    required this.firstNameEn, required this.fatherNameEn, required this.grandFatherNameEn,
    required this.dobEthiopian, required this.dobGregorian, required this.age,
    required this.genderAm, required this.genderEn, required this.faydaFan, this.photoPath,
    required this.phone, required this.cityAm, required this.cityEn,
    required this.subCityAm, required this.subCityEn, required this.woredaAm, required this.woredaEn,
    required this.occupation, required this.pin,
    this.isAdmin = false, this.isSuperAdmin = false, this.isApproved = true,
    required this.benFirstNameAm, required this.benFatherNameAm, required this.benGrandFatherNameAm,
    required this.benFirstNameEn, required this.benFatherNameEn, required this.benGrandFatherNameEn,
    required this.benDobEthiopian, required this.benDobGregorian, required this.benAge,
    required this.benGenderAm, required this.benGenderEn, required this.benFaydaFan, this.benPhotoPath,
    required this.benPhone, required this.benCityAm, required this.benCityEn,
    required this.benSubCityAm, required this.benSubCityEn, required this.benWoredaAm, required this.benWoredaEn,
    required this.benRelationship,
    this.savings = 0.0, this.sharesCount = 0, this.loanTaken = 0.0, this.loanPaid = 0.0, this.dividend = 0.0,
  });

  String get fullNameAm => '$firstNameAm $fatherNameAm $grandFatherNameAm'.trim();
  String get fullNameEn => '$firstNameEn $fatherNameEn $grandFatherNameEn'.trim();
  String get benFullNameAm => '$benFirstNameAm $benFatherNameAm $benGrandFatherNameAm'.trim();
  String get benFullNameEn => '$benFirstNameEn $benFatherNameEn $benGrandFatherNameEn'.trim();
  String get fullAddressAm => '$cityAm፣ $subCityAm፣ ወረዳ $woredaAm';
  double get shareValue => sharesCount * 1000.0;
  double get savingsInterest5Percent => savings * 0.05;
  double get loanCapacity3x => savings * 3.0;
  double get remainingLoan => (loanTaken - loanPaid) < 0 ? 0.0 : (loanTaken - loanPaid);

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstNameAm': firstNameAm, 'fatherNameAm': fatherNameAm, 'grandFatherNameAm': grandFatherNameAm,
    'firstNameEn': firstNameEn, 'fatherNameEn': fatherNameEn, 'grandFatherNameEn': grandFatherNameEn,
    'dobEthiopian': dobEthiopian, 'dobGregorian': dobGregorian, 'age': age,
    'genderAm': genderAm, 'genderEn': genderEn, 'faydaFan': faydaFan, 'photoPath': photoPath,
    'phone': phone, 'cityAm': cityAm, 'cityEn': cityEn,
    'subCityAm': subCityAm, 'subCityEn': subCityEn, 'woredaAm': woredaAm, 'woredaEn': woredaEn,
    'occupation': occupation, 'pin': pin,
    'isAdmin': isAdmin, 'isSuperAdmin': isSuperAdmin, 'isApproved': isApproved,
    'benFirstNameAm': benFirstNameAm, 'benFatherNameAm': benFatherNameAm, 'benGrandFatherNameAm': benGrandFatherNameAm,
    'benFirstNameEn': benFirstNameEn, 'benFatherNameEn': benFatherNameEn, 'benGrandFatherNameEn': benGrandFatherNameEn,
    'benDobEthiopian': benDobEthiopian, 'benDobGregorian': benDobGregorian, 'benAge': benAge,
    'benGenderAm': benGenderAm, 'benGenderEn': benGenderEn, 'benFaydaFan': benFaydaFan, 'benPhotoPath': benPhotoPath,
    'benPhone': benPhone, 'benCityAm': benCityAm, 'benCityEn': benCityEn,
    'benSubCityAm': benSubCityAm, 'benSubCityEn': benSubCityEn, 'benWoredaAm': benWoredaAm, 'benWoredaEn': benWoredaEn,
    'benRelationship': benRelationship,
    'savings': savings, 'sharesCount': sharesCount, 'loanTaken': loanTaken, 'loanPaid': loanPaid, 'dividend': dividend,
  };

  factory MemberModel.fromJson(Map<String, dynamic> j) => MemberModel(
    id: j['id'] ?? '',
    firstNameAm: j['firstNameAm'] ?? '', fatherNameAm: j['fatherNameAm'] ?? '', grandFatherNameAm: j['grandFatherNameAm'] ?? '',
    firstNameEn: j['firstNameEn'] ?? '', fatherNameEn: j['fatherNameEn'] ?? '', grandFatherNameEn: j['grandFatherNameEn'] ?? '',
    dobEthiopian: j['dobEthiopian'] ?? '', dobGregorian: j['dobGregorian'] ?? '', age: j['age'] ?? 25,
    genderAm: j['genderAm'] ?? '', genderEn: j['genderEn'] ?? '', faydaFan: j['faydaFan'] ?? '', photoPath: j['photoPath'],
    phone: j['phone'] ?? '', cityAm: j['cityAm'] ?? '', cityEn: j['cityEn'] ?? '',
    subCityAm: j['subCityAm'] ?? '', subCityEn: j['subCityEn'] ?? '', woredaAm: j['woredaAm'] ?? '', woredaEn: j['woredaEn'] ?? '',
    occupation: j['occupation'] ?? '', pin: j['pin'] ?? '1234',
    isAdmin: j['isAdmin'] ?? false, isSuperAdmin: j['isSuperAdmin'] ?? false, isApproved: j['isApproved'] ?? true,
    benFirstNameAm: j['benFirstNameAm'] ?? '', benFatherNameAm: j['benFatherNameAm'] ?? '', benGrandFatherNameAm: j['benGrandFatherNameAm'] ?? '',
    benFirstNameEn: j['benFirstNameEn'] ?? '', benFatherNameEn: j['benFatherNameEn'] ?? '', benGrandFatherNameEn: j['benGrandFatherNameEn'] ?? '',
    benDobEthiopian: j['benDobEthiopian'] ?? '', benDobGregorian: j['benDobGregorian'] ?? '', benAge: j['benAge'] ?? 25,
    benGenderAm: j['benGenderAm'] ?? '', benGenderEn: j['benGenderEn'] ?? '', benFaydaFan: j['benFaydaFan'] ?? '', benPhotoPath: j['benPhotoPath'],
    benPhone: j['benPhone'] ?? '', benCityAm: j['benCityAm'] ?? '', benCityEn: j['benCityEn'] ?? '',
    benSubCityAm: j['benSubCityAm'] ?? '', benSubCityEn: j['benSubCityEn'] ?? '', benWoredaAm: j['benWoredaAm'] ?? '', benWoredaEn: j['benWoredaEn'] ?? '',
    benRelationship: j['benRelationship'] ?? '',
    savings: (j['savings'] ?? 0).toDouble(), sharesCount: j['sharesCount'] ?? 0,
    loanTaken: (j['loanTaken'] ?? 0).toDouble(), loanPaid: (j['loanPaid'] ?? 0).toDouble(), dividend: (j['dividend'] ?? 0).toDouble(),
  );
}

class PaymentRequestModel {
  String id, memberId, memberName, type, receiptNo, paymentDate;
  double amount, bankServiceCharge, netAmount;
  String? receiptImagePath;
  bool isApproved;

  PaymentRequestModel({
    required this.id, required this.memberId, required this.memberName, required this.type,
    required this.amount, this.bankServiceCharge = 0.0, required this.netAmount,
    required this.receiptNo, required this.paymentDate, this.receiptImagePath, this.isApproved = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'memberId': memberId, 'memberName': memberName, 'type': type,
    'amount': amount, 'bankServiceCharge': bankServiceCharge, 'netAmount': netAmount,
    'receiptNo': receiptNo, 'paymentDate': paymentDate, 'receiptImagePath': receiptImagePath, 'isApproved': isApproved,
  };

  factory PaymentRequestModel.fromJson(Map<String, dynamic> j) => PaymentRequestModel(
    id: j['id'] ?? '', memberId: j['memberId'] ?? '', memberName: j['memberName'] ?? '', type: j['type'] ?? '',
    amount: (j['amount'] ?? 0).toDouble(), bankServiceCharge: (j['bankServiceCharge'] ?? 0).toDouble(),
    netAmount: (j['netAmount'] ?? j['amount'] ?? 0).toDouble(), receiptNo: j['receiptNo'] ?? '',
    paymentDate: j['paymentDate'] ?? '', receiptImagePath: j['receiptImagePath'], isApproved: j['isApproved'] ?? false,
  );
}

class LoanRequestModel {
  String id, memberId, memberName, loanType, purpose, guarantorId, date;
  double amount, monthlyPayment, totalInterest, totalReturn;
  int months;
  bool isApproved;

  LoanRequestModel({
    required this.id, required this.memberId, required this.memberName, required this.loanType,
    required this.amount, required this.months, required this.monthlyPayment,
    required this.totalInterest, required this.totalReturn, required this.purpose,
    required this.guarantorId, required this.date, this.isApproved = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'memberId': memberId, 'memberName': memberName, 'loanType': loanType,
    'amount': amount, 'months': months, 'monthlyPayment': monthlyPayment,
    'totalInterest': totalInterest, 'totalReturn': totalReturn, 'purpose': purpose,
    'guarantorId': guarantorId, 'date': date, 'isApproved': isApproved,
  };

  factory LoanRequestModel.fromJson(Map<String, dynamic> j) => LoanRequestModel(
    id: j['id'] ?? '', memberId: j['memberId'] ?? '', memberName: j['memberName'] ?? '', loanType: j['loanType'] ?? '',
    amount: (j['amount'] ?? 0).toDouble(), months: j['months'] ?? 12,
    monthlyPayment: (j['monthlyPayment'] ?? 0).toDouble(), totalInterest: (j['totalInterest'] ?? 0).toDouble(),
    totalReturn: (j['totalReturn'] ?? 0).toDouble(), purpose: j['purpose'] ?? '',
    guarantorId: j['guarantorId'] ?? '', date: j['date'] ?? '', isApproved: j['isApproved'] ?? false,
  );
}

class ExpenseModel {
  String id, reason, spentBy, date;
  double amount;
  ExpenseModel({required this.id, required this.reason, required this.amount, required this.spentBy, required this.date});
  Map<String, dynamic> toJson() => {'id': id, 'reason': reason, 'amount': amount, 'spentBy': spentBy, 'date': date};
factory ExpenseModel.fromJson(Map<String, dynamic> j) => ExpenseModel(
id: j['id'] ?? '', reason: j['reason'] ?? '', amount: (j['amount'] ?? 0).toDouble(), spentBy: j['spentBy'] ?? '', date: j['date'] ?? '',
);
}
class PolicyDocModel {
String key, titleAm, titleEn;
String? filePath, fileName;
PolicyDocModel({required this.key, required this.titleAm, required this.titleEn, this.filePath, this.fileName});
Map<String, dynamic> toJson() => {'key': key, 'titleAm': titleAm, 'titleEn': titleEn, 'filePath': filePath, 'fileName': fileName};
factory PolicyDocModel.fromJson(Map<String, dynamic> j) => PolicyDocModel(
key: j['key'] ?? '', titleAm: j['titleAm'] ?? '', titleEn: j['titleEn'] ?? '', filePath: j['filePath'], fileName: j['fileName'],
);
}




  
