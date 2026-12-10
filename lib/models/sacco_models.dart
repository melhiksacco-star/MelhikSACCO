class MemberModel {
  String id;
  String firstName;
  String fatherName;
  String grandFatherName;
  String faydaFan;
  String phone;
  String dob;
  int age;
  String gender;
  String nationality;
  String address;
  String occupation;
  String pin;
  bool isAdmin;
  bool isSuperAdmin;
  bool isApproved;
  String? photoPath;

  // Optional bilingual Fayda/address fields; nullable defaults keep older
  // locally stored member records backward compatible.
  String firstNameAm;
  String fatherNameAm;
  String grandFatherNameAm;
  String firstNameEn;
  String fatherNameEn;
  String grandFatherNameEn;
  String dobGregorian;
  String dobEthiopian;
  String cityAm;
  String cityEn;
  String subCityAm;
  String subCityEn;
  String woredaAm;
  String woredaEn;

  String benFirstName;
  String benFatherName;
  String benGrandFatherName;
  String benFaydaFan;
  String benDob;
  int benAge;
  String benGender;
  String benPhone;
  String benRelationship;

  double savings;
  int sharesCount;
  double loanTaken;
  double loanPaid;
  double dividend;

  MemberModel({
    required this.id,
    required this.firstName,
    required this.fatherName,
    required this.grandFatherName,
    required this.faydaFan,
    required this.phone,
    required this.dob,
    required this.age,
    required this.gender,
    this.nationality = 'ኢትዮጵያዊ (Ethiopian)',
    required this.address,
    required this.occupation,
    required this.pin,
    this.isAdmin = false,
    this.isSuperAdmin = false,
    this.isApproved = true,
    this.photoPath,
    this.firstNameAm = '',
    this.fatherNameAm = '',
    this.grandFatherNameAm = '',
    this.firstNameEn = '',
    this.fatherNameEn = '',
    this.grandFatherNameEn = '',
    this.dobGregorian = '',
    this.dobEthiopian = '',
    this.cityAm = '',
    this.cityEn = '',
    this.subCityAm = '',
    this.subCityEn = '',
    this.woredaAm = '',
    this.woredaEn = '',
    required this.benFirstName,
    required this.benFatherName,
    required this.benGrandFatherName,
    required this.benFaydaFan,
    this.benDob = '01/Jan/1995',
    this.benAge = 30,
    this.benGender = 'ሴት',
    required this.benPhone,
    required this.benRelationship,
    this.savings = 0.0,
    this.sharesCount = 0,
    this.loanTaken = 0.0,
    this.loanPaid = 0.0,
    this.dividend = 0.0,
  });

  String get fullName => '$firstName $fatherName $grandFatherName'.trim();
  String get benFullName => '$benFirstName $benFatherName $benGrandFatherName'.trim();
  double get shareValue => sharesCount * 1000.0;
  double get savingsInterest5Percent => savings * 0.05;
  double get loanCapacity3x => savings * 3.0;
  double get remainingLoan => (loanTaken - loanPaid) < 0 ? 0.0 : (loanTaken - loanPaid);

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'fatherName': fatherName,
        'grandFatherName': grandFatherName,
        'faydaFan': faydaFan,
        'phone': phone,
        'dob': dob,
        'age': age,
        'gender': gender,
        'nationality': nationality,
        'address': address,
        'occupation': occupation,
        'pin': pin,
        'isAdmin': isAdmin,
        'isSuperAdmin': isSuperAdmin,
        'isApproved': isApproved,
        'photoPath': photoPath,
        'firstNameAm': firstNameAm,
        'fatherNameAm': fatherNameAm,
        'grandFatherNameAm': grandFatherNameAm,
        'firstNameEn': firstNameEn,
        'fatherNameEn': fatherNameEn,
        'grandFatherNameEn': grandFatherNameEn,
        'dobGregorian': dobGregorian,
        'dobEthiopian': dobEthiopian,
        'cityAm': cityAm,
        'cityEn': cityEn,
        'subCityAm': subCityAm,
        'subCityEn': subCityEn,
        'woredaAm': woredaAm,
        'woredaEn': woredaEn,
        'benFirstName': benFirstName,
        'benFatherName': benFatherName,
        'benGrandFatherName': benGrandFatherName,
        'benFaydaFan': benFaydaFan,
        'benDob': benDob,
        'benAge': benAge,
        'benGender': benGender,
        'benPhone': benPhone,
        'benRelationship': benRelationship,
        'savings': savings,
        'sharesCount': sharesCount,
        'loanTaken': loanTaken,
        'loanPaid': loanPaid,
        'dividend': dividend,
      };

  factory MemberModel.fromJson(Map<String, dynamic> j) => MemberModel(
        id: j['id'] ?? '',
        firstName: j['firstName'] ?? '',
        fatherName: j['fatherName'] ?? '',
        grandFatherName: j['grandFatherName'] ?? '',
        faydaFan: j['faydaFan'] ?? '',
        phone: j['phone'] ?? '',
        dob: j['dob'] ?? '',
        age: j['age'] ?? 25,
        gender: j['gender'] ?? 'ወንድ',
        nationality: j['nationality'] ?? 'ኢትዮጵያዊ (Ethiopian)',
        address: j['address'] ?? '',
        occupation: j['occupation'] ?? '',
        pin: j['pin'] ?? '1234',
        isAdmin: j['isAdmin'] ?? false,
        isSuperAdmin: j['isSuperAdmin'] ?? false,
        isApproved: j['isApproved'] ?? true,
        photoPath: j['photoPath'],
        firstNameAm: j['firstNameAm'] ?? '',
        fatherNameAm: j['fatherNameAm'] ?? '',
        grandFatherNameAm: j['grandFatherNameAm'] ?? '',
        firstNameEn: j['firstNameEn'] ?? '',
        fatherNameEn: j['fatherNameEn'] ?? '',
        grandFatherNameEn: j['grandFatherNameEn'] ?? '',
        dobGregorian: j['dobGregorian'] ?? '',
        dobEthiopian: j['dobEthiopian'] ?? '',
        cityAm: j['cityAm'] ?? '',
        cityEn: j['cityEn'] ?? '',
        subCityAm: j['subCityAm'] ?? '',
        subCityEn: j['subCityEn'] ?? '',
        woredaAm: j['woredaAm'] ?? '',
        woredaEn: j['woredaEn'] ?? '',
        benFirstName: j['benFirstName'] ?? '',
        benFatherName: j['benFatherName'] ?? '',
        benGrandFatherName: j['benGrandFatherName'] ?? '',
        benFaydaFan: j['benFaydaFan'] ?? '',
        benDob: j['benDob'] ?? '',
        benAge: j['benAge'] ?? 25,
        benGender: j['benGender'] ?? 'ሴት',
        benPhone: j['benPhone'] ?? '',
        benRelationship: j['benRelationship'] ?? 'እህት',
        savings: (j['savings'] ?? 0).toDouble(),
        sharesCount: j['sharesCount'] ?? 0,
        loanTaken: (j['loanTaken'] ?? 0).toDouble(),
        loanPaid: (j['loanPaid'] ?? 0).toDouble(),
        dividend: (j['dividend'] ?? 0).toDouble(),
      );
}

class PaymentRequestModel {
  String id;
  String memberId;
  String memberName;
  String type;
  double amount;
  String receiptNo;
  String date;
  String? receiptImagePath;
  bool isApproved;

  PaymentRequestModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.type,
    required this.amount,
    required this.receiptNo,
    required this.date,
    this.receiptImagePath,
    this.isApproved = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'memberId': memberId,
        'memberName': memberName,
        'type': type,
        'amount': amount,
        'receiptNo': receiptNo,
        'date': date,
        'receiptImagePath': receiptImagePath,
        'isApproved': isApproved,
      };

  factory PaymentRequestModel.fromJson(Map<String, dynamic> j) => PaymentRequestModel(
        id: j['id'] ?? '',
        memberId: j['memberId'] ?? '',
        memberName: j['memberName'] ?? '',
        type: j['type'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        receiptNo: j['receiptNo'] ?? '',
        date: j['date'] ?? '',
        receiptImagePath: j['receiptImagePath'],
        isApproved: j['isApproved'] ?? false,
      );
}

class LoanRequestModel {
  String id;
  String memberId;
  String memberName;
  String loanType;
  double amount;
  int months;
  double monthlyPayment;
  double totalInterest;
  double totalReturn;
  String purpose;
  String guarantorId;
  String date;
  bool isApproved;

  LoanRequestModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.loanType,
    required this.amount,
    required this.months,
    required this.monthlyPayment,
    required this.totalInterest,
    required this.totalReturn,
    required this.purpose,
    required this.guarantorId,
    required this.date,
    this.isApproved = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'memberId': memberId,
        'memberName': memberName,
        'loanType': loanType,
        'amount': amount,
        'months': months,
        'monthlyPayment': monthlyPayment,
        'totalInterest': totalInterest,
        'totalReturn': totalReturn,
        'purpose': purpose,
        'guarantorId': guarantorId,
        'date': date,
        'isApproved': isApproved,
      };

  factory LoanRequestModel.fromJson(Map<String, dynamic> j) => LoanRequestModel(
        id: j['id'] ?? '',
        memberId: j['memberId'] ?? '',
        memberName: j['memberName'] ?? '',
        loanType: j['loanType'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        months: j['months'] ?? 12,
        monthlyPayment: (j['monthlyPayment'] ?? 0).toDouble(),
        totalInterest: (j['totalInterest'] ?? 0).toDouble(),
        totalReturn: (j['totalReturn'] ?? 0).toDouble(),
        purpose: j['purpose'] ?? '',
        guarantorId: j['guarantorId'] ?? '',
        date: j['date'] ?? '',
        isApproved: j['isApproved'] ?? false,
      );
}

class ExpenseModel {
  String id;
  String reason;
  double amount;
  String spentBy;
  String date;

  ExpenseModel({
    required this.id,
    required this.reason,
    required this.amount,
    required this.spentBy,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'reason': reason,
        'amount': amount,
        'spentBy': spentBy,
        'date': date,
      };

  factory ExpenseModel.fromJson(Map<String, dynamic> j) => ExpenseModel(
        id: j['id'] ?? '',
        reason: j['reason'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        spentBy: j['spentBy'] ?? '',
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
