class MemberModel {
  String id; // MLK/SAV/00001
  String loanAccountId; // MLK/LOAN/00001
  String firstNameAm;
  String fatherNameAm;
  String grandFatherNameAm;
  String firstNameEn;
  String fatherNameEn;
  String grandFatherNameEn;
  String dobEthiopian;
  String dobGregorian;
  int age;
  String genderAm;
  String genderEn;
  String faydaFan;
  String? photoPath;
  String phone;
  String cityAm;
  String cityEn;
  String subCityAm;
  String subCityEn;
  String woredaAm;
  String woredaEn;
  String occupation;
  String pin;
  bool isAdmin;
  bool isSuperAdmin;
  bool isApproved;
  double savings;
  int sharesCount;
  double loanTaken;
  double loanPaid;
  double dividend;

  String benFirstNameAm;
  String benFatherNameAm;
  String benGrandFatherNameAm;
  String benFirstNameEn;
  String benFatherNameEn;
  String benGrandFatherNameEn;
  String benDobEthiopian;
  String benDobGregorian;
  int benAge;
  String benGenderAm;
  String benGenderEn;
  String benFaydaFan;
  String? benPhotoPath;
  String benPhone;
  String benCityAm;
  String benCityEn;
  String benSubCityAm;
  String benSubCityEn;
  String benWoredaAm;
  String benWoredaEn;
  String benRelationship;

  MemberModel({
    required this.id,
    String? loanAccountId,
    this.firstNameAm = '',
    this.fatherNameAm = '',
    this.grandFatherNameAm = '',
    this.firstNameEn = '',
    this.fatherNameEn = '',
    this.grandFatherNameEn = '',
    this.dobEthiopian = '',
    this.dobGregorian = '',
    this.age = 18,
    this.genderAm = '',
    this.genderEn = '',
    this.faydaFan = '',
    this.photoPath,
    required this.phone,
    this.cityAm = '',
    this.cityEn = '',
    this.subCityAm = '',
    this.subCityEn = '',
    this.woredaAm = '',
    this.woredaEn = '',
    this.occupation = '',
    required this.pin,
    this.isAdmin = false,
    this.isSuperAdmin = false,
    this.isApproved = false,
    this.savings = 0.0,
    this.sharesCount = 0,
    this.loanTaken = 0.0,
    this.loanPaid = 0.0,
    this.dividend = 0.0,
    this.benFirstNameAm = '',
    this.benFatherNameAm = '',
    this.benGrandFatherNameAm = '',
    this.benFirstNameEn = '',
    this.benFatherNameEn = '',
    this.benGrandFatherNameEn = '',
    this.benDobEthiopian = '',
    this.benDobGregorian = '',
    this.benAge = 18,
    this.benGenderAm = '',
    this.benGenderEn = '',
    this.benFaydaFan = '',
    this.benPhotoPath,
    this.benPhone = '',
    this.benCityAm = '',
    this.benCityEn = '',
    this.benSubCityAm = '',
    this.benSubCityEn = '',
    this.benWoredaAm = '',
    this.benWoredaEn = '',
    this.benRelationship = '',
  }) : loanAccountId = loanAccountId ?? id.replaceFirst('MLK/SAV/', 'MLK/LOAN/');

  String get fullNameAm => '$firstNameAm $fatherNameAm $grandFatherNameAm'.trim();
  String get fullNameEn => '$firstNameEn $fatherNameEn $grandFatherNameEn'.trim();
  String get benFullNameAm => '$benFirstNameAm $benFatherNameAm $benGrandFatherNameAm'.trim();
  String get benFullNameEn => '$benFirstNameEn $benFatherNameEn $benGrandFatherNameEn'.trim();
  String get fullAddressAm => '$cityAm፣ $subCityAm፣ ወረዳ $woredaAm'.trim();
  double get shareValue => sharesCount * 1000.0;
  double get loanCapacity3x => savings * 3.0;
  double get loanCapacity2x => savings * 2.0;
  double get remainingLoan => (loanTaken - loanPaid) < 0 ? 0.0 : (loanTaken - loanPaid);

  Map<String, dynamic> toJson() => {
        'id': id,
        'loanAccountId': loanAccountId,
        'firstNameAm': firstNameAm,
        'fatherNameAm': fatherNameAm,
        'grandFatherNameAm': grandFatherNameAm,
        'firstNameEn': firstNameEn,
        'fatherNameEn': fatherNameEn,
        'grandFatherNameEn': grandFatherNameEn,
        'dobEthiopian': dobEthiopian,
        'dobGregorian': dobGregorian,
        'age': age,
        'genderAm': genderAm,
        'genderEn': genderEn,
        'faydaFan': faydaFan,
        'photoPath': photoPath,
        'phone': phone,
        'cityAm': cityAm,
        'cityEn': cityEn,
        'subCityAm': subCityAm,
        'subCityEn': subCityEn,
        'woredaAm': woredaAm,
        'woredaEn': woredaEn,
        'occupation': occupation,
        'pin': pin,
        'isAdmin': isAdmin,
        'isSuperAdmin': isSuperAdmin,
        'isApproved': isApproved,
        'savings': savings,
        'sharesCount': sharesCount,
        'loanTaken': loanTaken,
        'loanPaid': loanPaid,
        'dividend': dividend,
        'benFirstNameAm': benFirstNameAm,
        'benFatherNameAm': benFatherNameAm,
        'benGrandFatherNameAm': benGrandFatherNameAm,
        'benFirstNameEn': benFirstNameEn,
        'benFatherNameEn': benFatherNameEn,
        'benGrandFatherNameEn': benGrandFatherNameEn,
        'benDobEthiopian': benDobEthiopian,
        'benDobGregorian': benDobGregorian,
        'benAge': benAge,
        'benGenderAm': benGenderAm,
        'benGenderEn': benGenderEn,
        'benFaydaFan': benFaydaFan,
        'benPhotoPath': benPhotoPath,
        'benPhone': benPhone,
        'benCityAm': benCityAm,
        'benCityEn': benCityEn,
        'benSubCityAm': benSubCityAm,
        'benSubCityEn': benSubCityEn,
        'benWoredaAm': benWoredaAm,
        'benWoredaEn': benWoredaEn,
        'benRelationship': benRelationship,
      };

  factory MemberModel.fromJson(Map<String, dynamic> j) => MemberModel(
        id: j['id'] ?? '',
        loanAccountId: j['loanAccountId'],
        firstNameAm: j['firstNameAm'] ?? '',
        fatherNameAm: j['fatherNameAm'] ?? '',
        grandFatherNameAm: j['grandFatherNameAm'] ?? '',
        firstNameEn: j['firstNameEn'] ?? '',
        fatherNameEn: j['fatherNameEn'] ?? '',
        grandFatherNameEn: j['grandFatherNameEn'] ?? '',
        dobEthiopian: j['dobEthiopian'] ?? '',
        dobGregorian: j['dobGregorian'] ?? '',
        age: j['age'] ?? 18,
        genderAm: j['genderAm'] ?? '',
        genderEn: j['genderEn'] ?? '',
        faydaFan: j['faydaFan'] ?? '',
        photoPath: j['photoPath'],
        phone: j['phone'] ?? '',
        cityAm: j['cityAm'] ?? '',
        cityEn: j['cityEn'] ?? '',
        subCityAm: j['subCityAm'] ?? '',
        subCityEn: j['subCityEn'] ?? '',
        woredaAm: j['woredaAm'] ?? '',
        woredaEn: j['woredaEn'] ?? '',
        occupation: j['occupation'] ?? '',
        pin: j['pin'] ?? '0000',
        isAdmin: j['isAdmin'] ?? false,
        isSuperAdmin: j['isSuperAdmin'] ?? false,
        isApproved: j['isApproved'] ?? false,
        savings: (j['savings'] ?? 0.0).toDouble(),
        sharesCount: j['sharesCount'] ?? 0,
        loanTaken: (j['loanTaken'] ?? 0.0).toDouble(),
        loanPaid: (j['loanPaid'] ?? 0.0).toDouble(),
        dividend: (j['dividend'] ?? 0.0).toDouble(),
        benFirstNameAm: j['benFirstNameAm'] ?? '',
        benFatherNameAm: j['benFatherNameAm'] ?? '',
        benGrandFatherNameAm: j['benGrandFatherNameAm'] ?? '',
        benFirstNameEn: j['benFirstNameEn'] ?? '',
        benFatherNameEn: j['benFatherNameEn'] ?? '',
        benGrandFatherNameEn: j['benGrandFatherNameEn'] ?? '',
        benDobEthiopian: j['benDobEthiopian'] ?? '',
        benDobGregorian: j['benDobGregorian'] ?? '',
        benAge: j['benAge'] ?? 18,
        benGenderAm: j['benGenderAm'] ?? '',
        benGenderEn: j['benGenderEn'] ?? '',
        benFaydaFan: j['benFaydaFan'] ?? '',
        benPhotoPath: j['benPhotoPath'],
        benPhone: j['benPhone'] ?? '',
        benCityAm: j['benCityAm'] ?? '',
        benCityEn: j['benCityEn'] ?? '',
        benSubCityAm: j['benSubCityAm'] ?? '',
        benSubCityEn: j['benSubCityEn'] ?? '',
        benWoredaAm: j['benWoredaAm'] ?? '',
        benWoredaEn: j['benWoredaEn'] ?? '',
        benRelationship: j['benRelationship'] ?? '',
      );
}

class PaymentRequestModel {
  String id;
  String memberId;
  String memberName;
  String type;
  double amount;
  double bankServiceCharge;
  double netAmount;
  String receiptNo;
  String paymentDate;
  String? receiptImagePath;
  bool isApproved;

  PaymentRequestModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.type,
    required this.amount,
    this.bankServiceCharge = 0.0,
    double? netAmount,
    required this.receiptNo,
    required this.paymentDate,
    this.receiptImagePath,
    this.isApproved = false,
  }) : netAmount = netAmount ?? (amount - bankServiceCharge);

  Map<String, dynamic> toJson() => {
        'id': id,
        'memberId': memberId,
        'memberName': memberName,
        'type': type,
        'amount': amount,
        'bankServiceCharge': bankServiceCharge,
        'netAmount': netAmount,
        'receiptNo': receiptNo,
        'paymentDate': paymentDate,
        'receiptImagePath': receiptImagePath,
        'isApproved': isApproved,
      };

  factory PaymentRequestModel.fromJson(Map<String, dynamic> j) => PaymentRequestModel(
        id: j['id'] ?? '',
        memberId: j['memberId'] ?? '',
        memberName: j['memberName'] ?? '',
        type: j['type'] ?? '',
        amount: (j['amount'] ?? 0.0).toDouble(),
        bankServiceCharge: (j['bankServiceCharge'] ?? 0.0).toDouble(),
        netAmount: (j['netAmount'] ?? j['amount'] ?? 0.0).toDouble(),
        receiptNo: j['receiptNo'] ?? '',
        paymentDate: j['paymentDate'] ?? '',
        receiptImagePath: j['receiptImagePath'],
        isApproved: j['isApproved'] ?? false,
      );
}

class LoanRequestModel {
  String id;
  String memberId;
  String loanAccountId;
  String memberName;
  String loanType;
  double interestRate;
  double amount;
  int months;
  double monthlyPayment;
  double totalInterest;
  double totalReturn;
  String purpose;
  String guarantorId;
  String guarantorStatus;
  String date;
  bool isApproved;

  LoanRequestModel({
    required this.id,
    required this.memberId,
    String? loanAccountId,
    required this.memberName,
    required this.loanType,
    this.interestRate = 12.0,
    required this.amount,
    required this.months,
required this.monthlyPayment,
required this.totalInterest,
required this.totalReturn,
required this.purpose,
required this.guarantorId,
this.guarantorStatus = 'pending',
required this.date,
this.isApproved = false,
}) : loanAccountId = loanAccountId ?? memberId.replaceFirst('MLK/SAV/', 'MLK/LOAN/');
Map<String, dynamic> toJson() => {
'id': id,
'memberId': memberId,
'loanAccountId': loanAccountId,
'memberName': memberName,
'loanType': loanType,
'interestRate': interestRate,
'amount': amount,
'months': months,
'monthlyPayment': monthlyPayment,
'totalInterest': totalInterest,
'totalReturn': totalReturn,
'purpose': purpose,
'guarantorId': guarantorId,
'guarantorStatus': guarantorStatus,
'date': date,
'isApproved': isApproved,
};
factory LoanRequestModel.fromJson(Map<String, dynamic> j) => LoanRequestModel(
id: j['id'] ?? '',
memberId: j['memberId'] ?? '',
loanAccountId: j['loanAccountId'],
memberName: j['memberName'] ?? '',
loanType: j['loanType'] ?? '',
interestRate: (j['interestRate'] ?? 12.0).toDouble(),
amount: (j['amount'] ?? 0.0).toDouble(),
months: j['months'] ?? 12,
monthlyPayment: (j['monthlyPayment'] ?? 0.0).toDouble(),
totalInterest: (j['totalInterest'] ?? 0.0).toDouble(),
totalReturn: (j['totalReturn'] ?? 0.0).toDouble(),
purpose: j['purpose'] ?? '',
guarantorId: j['guarantorId'] ?? '',
guarantorStatus: j['guarantorStatus'] ?? 'pending',
date: j['date'] ?? '',
isApproved: j['isApproved'] ?? false,
);
}
class ExpenseModel {
String id;
String reason;
double amount;
String spentBy;
String approvedBy;
String date;
ExpenseModel({
required this.id,
required this.reason,
required this.amount,
required this.spentBy,
this.approvedBy = 'Admin',
required this.date,
});
Map<String, dynamic> toJson() => {
'id': id,
'reason': reason,
'amount': amount,
'spentBy': spentBy,
'approvedBy': approvedBy,
'date': date,
};
factory ExpenseModel.fromJson(Map<String, dynamic> j) => ExpenseModel(
id: j['id'] ?? '',
reason: j['reason'] ?? '',
amount: (j['amount'] ?? 0.0).toDouble(),
spentBy: j['spentBy'] ?? '',
approvedBy: j['approvedBy'] ?? 'Admin',
date: j['date'] ?? '',
);
}
class PolicyDocModel {
String key;
String titleAm;
String titleEn;
String? filePath;
String? fileName;
PolicyDocModel({
required this.key,
required this.titleAm,
required this.titleEn,
this.filePath,
this.fileName,
});
Map<String, dynamic> toJson() => {
'key': key,
'titleAm': titleAm,
'titleEn': titleEn,
'filePath': filePath,
'fileName': fileName,
};
factory PolicyDocModel.fromJson(Map<String, dynamic> j) => PolicyDocModel(
key: j['key'] ?? '',
titleAm: j['titleAm'] ?? '',
titleEn: j['titleEn'] ?? '',
filePath: j['filePath'],
fileName: j['fileName'],
);
}

