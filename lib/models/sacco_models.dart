class MemberModel {
  String id, firstName, fatherName, grandFatherName, faydaFan, phone, dob;
  int age;
  String gender, genderAm, genderEn, nationality, address, educationLevel, occupation, pin;
  bool isAdmin, isSuperAdmin, isApproved;
  String? photoPath;

  String firstNameAm, fatherNameAm, grandFatherNameAm, firstNameEn, fatherNameEn, grandFatherNameEn;
  String dobGregorian, dobEthiopian, cityAm, cityEn, subCityAm, subCityEn, woredaAm, woredaEn;

  String benFirstName, benFatherName, benGrandFatherName;
  String benFirstNameAm, benFatherNameAm, benGrandFatherNameAm;
  String benFirstNameEn, benFatherNameEn, benGrandFatherNameEn;
  String benFaydaFan, benDob, benDobEthiopian;
  int benAge;
  String benGender, benGenderAm, benGenderEn, benPhone;
  String benCityAm, benCityEn, benSubCityAm, benSubCityEn, benWoredaAm, benWoredaEn, benRelationship;

  double savings, loanTaken, loanPaid, dividend;
  int sharesCount;

  MemberModel({
    required this.id, required this.firstName, required this.fatherName, required this.grandFatherName,
    required this.faydaFan, required this.phone, required this.dob, required this.age, required this.gender,
    this.genderAm = '', this.genderEn = '', this.nationality = 'ኢትዮጵያዊ | Ethiopian', required this.address,
    this.educationLevel = '', required this.occupation, required this.pin, this.isAdmin = false,
    this.isSuperAdmin = false, this.isApproved = true, this.photoPath, this.firstNameAm = '',
    this.fatherNameAm = '', this.grandFatherNameAm = '', this.firstNameEn = '', this.fatherNameEn = '',
    this.grandFatherNameEn = '', this.dobGregorian = '', this.dobEthiopian = '', this.cityAm = '',
    this.cityEn = '', this.subCityAm = '', this.subCityEn = '', this.woredaAm = '', this.woredaEn = '',
    required this.benFirstName, required this.benFatherName, required this.benGrandFatherName,
    this.benFirstNameAm = '', this.benFatherNameAm = '', this.benGrandFatherNameAm = '',
    this.benFirstNameEn = '', this.benFatherNameEn = '', this.benGrandFatherNameEn = '',
    required this.benFaydaFan, this.benDob = '01/Jan/1995', this.benDobEthiopian = '', this.benAge = 30,
    this.benGender = 'ሴት | Female', this.benGenderAm = '', this.benGenderEn = '', required this.benPhone,
    this.benCityAm = '', this.benCityEn = '', this.benSubCityAm = '', this.benSubCityEn = '',
    this.benWoredaAm = '', this.benWoredaEn = '', required this.benRelationship,
    this.savings = 0.0, this.sharesCount = 0, this.loanTaken = 0.0, this.loanPaid = 0.0, this.dividend = 0.0,
  });

  String get fullName => '$firstName $fatherName $grandFatherName'.trim();
  String get fullNameAm => '$firstNameAm $fatherNameAm $grandFatherNameAm'.trim();
  String get benFullName => '$benFirstName $benFatherName $benGrandFatherName'.trim();
  String get benFullNameAm => '$benFirstNameAm $benFatherNameAm $benGrandFatherNameAm'.trim();
  double get shareValue => sharesCount * 1000.0;
  double get savingsInterest5Percent => savings * 0.05;
  double get loanCapacity3x => savings * 3.0;
  double get remainingLoan => (loanTaken - loanPaid) < 0 ? 0.0 : (loanTaken - loanPaid);

  Map<String, dynamic> toJson() => {
    'id': id, 'firstName': firstName, 'fatherName': fatherName, 'grandFatherName': grandFatherName,
    'faydaFan': faydaFan, 'phone': phone, 'dob': dob, 'age': age, 'gender': gender,
    'genderAm': genderAm, 'genderEn': genderEn, 'nationality': nationality, 'address': address,
    'educationLevel': educationLevel, 'occupation': occupation, 'pin': pin, 'isAdmin': isAdmin,
    'isSuperAdmin': isSuperAdmin, 'isApproved': isApproved, 'photoPath': photoPath,
    'firstNameAm': firstNameAm, 'fatherNameAm': fatherNameAm, 'grandFatherNameAm': grandFatherNameAm,
    'firstNameEn': firstNameEn, 'fatherNameEn': fatherNameEn, 'grandFatherNameEn': grandFatherNameEn,
    'dobGregorian': dobGregorian, 'dobEthiopian': dobEthiopian, 'cityAm': cityAm, 'cityEn': cityEn,
    'subCityAm': subCityAm, 'subCityEn': subCityEn, 'woredaAm': woredaAm, 'woredaEn': woredaEn,
    'benFirstName': benFirstName, 'benFatherName': benFatherName, 'benGrandFatherName': benGrandFatherName,
    'benFirstNameAm': benFirstNameAm, 'benFatherNameAm': benFatherNameAm, 'benGrandFatherNameAm': benGrandFatherNameAm,
    'benFirstNameEn': benFirstNameEn, 'benFatherNameEn': benFatherNameEn, 'benGrandFatherNameEn': benGrandFatherNameEn,
    'benFaydaFan': benFaydaFan, 'benDob': benDob, 'benDobEthiopian': benDobEthiopian, 'benAge': benAge,
    'benGender': benGender, 'benGenderAm': benGenderAm, 'benGenderEn': benGenderEn, 'benPhone': benPhone,
    'benCityAm': benCityAm, 'benCityEn': benCityEn, 'benSubCityAm': benSubCityAm, 'benSubCityEn': benSubCityEn,
    'benWoredaAm': benWoredaAm, 'benWoredaEn': benWoredaEn, 'benRelationship': benRelationship,
    'savings': savings, 'sharesCount': sharesCount, 'loanTaken': loanTaken, 'loanPaid': loanPaid, 'dividend': dividend,
  };

  factory MemberModel.fromJson(Map<String, dynamic> j) => MemberModel(
    id: j['id'] ?? '', firstName: j['firstName'] ?? '', fatherName: j['fatherName'] ?? '',
    grandFatherName: j['grandFatherName'] ?? '', faydaFan: j['faydaFan'] ?? '', phone: j['phone'] ?? '',
    dob: j['dob'] ?? '', age: j['age'] ?? 25, gender: j['gender'] ?? 'ወንድ | Male',
    genderAm: j['genderAm'] ?? '', genderEn: j['genderEn'] ?? '',
    nationality: j['nationality'] ?? 'ኢትዮጵያዊ | Ethiopian', address: j['address'] ?? '',
    educationLevel: j['educationLevel'] ?? '', occupation: j['occupation'] ?? '', pin: j['pin'] ?? '1234',
    isAdmin: j['isAdmin'] ?? false, isSuperAdmin: j['isSuperAdmin'] ?? false, isApproved: j['isApproved'] ?? true,
    photoPath: j['photoPath'], firstNameAm: j['firstNameAm'] ?? '', fatherNameAm: j['fatherNameAm'] ?? '',
    grandFatherNameAm: j['grandFatherNameAm'] ?? '', firstNameEn: j['firstNameEn'] ?? '',
    fatherNameEn: j['fatherNameEn'] ?? '', grandFatherNameEn: j['grandFatherNameEn'] ?? '',
    dobGregorian: j['dobGregorian'] ?? '', dobEthiopian: j['dobEthiopian'] ?? '',
    cityAm: j['cityAm'] ?? '', cityEn: j['cityEn'] ?? '', subCityAm: j['subCityAm'] ?? '',
    subCityEn: j['subCityEn'] ?? '', woredaAm: j['woredaAm'] ?? '', woredaEn: j['woredaEn'] ?? '',
    benFirstName: j['benFirstName'] ?? '', benFatherName: j['benFatherName'] ?? '',
    benGrandFatherName: j['benGrandFatherName'] ?? '', benFirstNameAm: j['benFirstNameAm'] ?? '',
    benFatherNameAm: j['benFatherNameAm'] ?? '', benGrandFatherNameAm: j['benGrandFatherNameAm'] ?? '',
    benFirstNameEn: j['benFirstNameEn'] ?? '', benFatherNameEn: j['benFatherNameEn'] ?? '',
    benGrandFatherNameEn: j['benGrandFatherNameEn'] ?? '', benFaydaFan: j['benFaydaFan'] ?? '',
    benDob: j['benDob'] ?? '', benDobEthiopian: j['benDobEthiopian'] ?? '', benAge: j['benAge'] ?? 25,
    benGender: j['benGender'] ?? 'ሴት | Female', benGenderAm: j['benGenderAm'] ?? '',
    benGenderEn: j['benGenderEn'] ?? '', benPhone: j['benPhone'] ?? '', benCityAm: j['benCityAm'] ?? '',
    benCityEn: j['benCityEn'] ?? '', benSubCityAm: j['benSubCityAm'] ?? '', benSubCityEn: j['benSubCityEn'] ?? '',
    benWoredaAm: j['benWoredaAm'] ?? '', benWoredaEn: j['benWoredaEn'] ?? '',
    benRelationship: j['benRelationship'] ?? 'እህት | Sister',
    savings: (j['savings'] ?? 0).toDouble(), sharesCount: j['sharesCount'] ?? 0,
    loanTaken: (j['loanTaken'] ?? 0).toDouble(), loanPaid: (j['loanPaid'] ?? 0).toDouble(),
    dividend: (j['dividend'] ?? 0).toDouble(),
  );
}

class PaymentRequestModel {
  String id, memberId, memberName, type, receiptNo, date;
  double amount;
  String? receiptImagePath;
  bool isApproved;

  PaymentRequestModel({
    required this.id, required this.memberId, required this.memberName, required this.type,
    required this.amount, required this.receiptNo, required this.date,
    this.receiptImagePath, this.isApproved = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'memberId': memberId, 'memberName': memberName, 'type': type,
    'amount': amount, 'receiptNo': receiptNo, 'date': date,
    'receiptImagePath': receiptImagePath, 'isApproved': isApproved,
  };

  factory PaymentRequestModel.fromJson(Map<String, dynamic> j) => PaymentRequestModel(
    id: j['id'] ?? '', memberId: j['memberId'] ?? '', memberName: j['memberName'] ?? '',
    type: j['type'] ?? '', amount: (j['amount'] ?? 0).toDouble(), receiptNo: j['receiptNo'] ?? '',
    date: j['date'] ?? '', receiptImagePath: j['receiptImagePath'], isApproved: j['isApproved'] ?? false,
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
    id: j['id'] ?? '', memberId: j['memberId'] ?? '', memberName: j['memberName'] ?? '',
    loanType: j['loanType'] ?? '', amount: (j['amount'] ?? 0).toDouble(), months: j['months'] ?? 12,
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
id: j['id'] ?? '', reason: j['reason'] ?? '', amount: (j['amount'] ?? 0).toDouble(),
spentBy: j['spentBy'] ?? '', date: j['date'] ?? '',
);
}
class PolicyDocModel {
String key, titleAm, titleEn;
String? filePath, fileName;
PolicyDocModel({required this.key, required this.titleAm, required this.titleEn, this.filePath, this.fileName});
Map<String, dynamic> toJson() => {'key': key, 'titleAm': titleAm, 'titleEn': titleEn, 'filePath': filePath, 'fileName': fileName};
factory PolicyDocModel.fromJson(Map<String, dynamic> j) => PolicyDocModel(
key: j['key'] ?? '', titleAm: j['titleAm'] ?? '', titleEn: j['titleEn'] ?? '',
filePath: j['filePath'], fileName: j['fileName'],
);
}
