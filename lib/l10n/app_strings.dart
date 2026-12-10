class AppStrings {
  final bool isAmharic;
  AppStrings(this.isAmharic);

  String get appBrand => 'መልሕቅ|MELHIK';
  String get fullSaccoName => isAmharic
      ? 'መልሕቅ ገንዘብ ቁጠባና ብድር ኃ/የተ/መሠ/ኅ/ሥ/ማ'
      : 'Melhik Saving & Credit Cooperative Society Ltd.';
  String get motto => '«Your Tomorrow\'s Rest; Is Today\'s Choice»';
  String get langToggleLabel => isAmharic ? 'English' : 'አማርኛ';
  String get shortLangLabel => isAmharic ? 'EN' : 'አማ';

  // Onboarding
  String get skip => isAmharic ? 'ዝለል' : 'Skip';
  String get next => isAmharic ? 'ቀጣይ' : 'Next';
  String get getStarted => isAmharic ? 'ይጀምሩ' : 'Get Started';

  // Auth
  String get memberSignIn => isAmharic ? 'የአባላት መግቢያ' : 'Member Sign In';
  String get phone9Digits => isAmharic ? 'ስልክ (9 አሃዝ)' : 'Phone (9 digits)';
  String get pin4Digits => isAmharic ? 'ባለ 4-አሃዝ ፒን (PIN)' : '4-Digit Numeric PIN';
  String get signIn => isAmharic ? 'ግባ' : 'Sign In';
  String get newMemberReg => isAmharic ? 'አዲስ አባልነት ምዝገባ' : 'New Member Registration';

  // Registration Steps
  String get step1Title => isAmharic ? '1. የአባል መረጃ እና ፋይዳ (Fayda KYC)' : '1. Member Info & Fayda KYC';
  String get step2Title => isAmharic ? '2. ስልክ ቁጥር ማረጋገጫ (OTP)' : '2. Phone Verification (OTP)';
  String get step3Title => isAmharic ? '3. የወራሽ መረጃ (Beneficiary)' : '3. Beneficiary Information';
  String get step4Title => isAmharic ? '4. ክፍያ፣ ደረሰኝ እና ፒን (PIN)' : '4. Payment, Receipt & PIN';

  String get scanFaydaFront => isAmharic ? 'የፋይዳ የፊት ገጽ Scan / አንሳ' : 'Scan / Capture Fayda Front';
  String get scanFaydaBack => isAmharic ? 'የፋይዳ የጀርባ ገጽ Scan / አንሳ' : 'Scan / Capture Fayda Back';
  String get faydaFan => isAmharic ? 'የፋይዳ ቁጥር (16-Digit FAN)' : 'Fayda Number (16-Digit FAN)';
  String get verify => isAmharic ? 'አረጋግጥ' : 'Verify';
  String get firstName => isAmharic ? 'የመጀመሪያ ስም' : 'First Name';
  String get fatherName => isAmharic ? 'የአባት ስም' : 'Father\'s Name';
  String get grandFatherName => isAmharic ? 'የአያት ስም' : 'Grandfather\'s Name';
  String get dob => isAmharic ? 'የትውልድ ቀን' : 'Date of Birth';
  String get age => isAmharic ? 'ዕድሜ' : 'Age';
  String get gender => isAmharic ? 'ጾታ' : 'Gender';
  String get male => isAmharic ? 'ወንድ' : 'Male';
  String get female => isAmharic ? 'ሴት' : 'Female';
  String get address => isAmharic ? 'መኖሪያ አድራሻ' : 'Residential Address';
  String get occupation => isAmharic ? 'የሥራ ዘርፍ' : 'Occupation';
  String get attachPassport => isAmharic ? 'ፓስፖርት መጠን ፎቶ አያይዝ' : 'Attach Passport Photo';
  String get relationship => isAmharic ? 'የዝምድና አይነት' : 'Relationship';
  String get continueBtn => isAmharic ? 'ቀጥል' : 'Continue';
  String get cancelBtn => isAmharic ? 'ሰርዝ' : 'Cancel';
  String get completeReg => isAmharic ? 'ምዝገባን አጠናቅቅ' : 'Complete Registration';

  // Bottom Navigation (6 Tabs)
  String get navHome => isAmharic ? 'ዋና ገጽ' : 'Home';
  String get navStatement => isAmharic ? 'መግለጫ' : 'Statement';
  String get navLoans => isAmharic ? 'ብድር' : 'Loans';
  String get navAbout => isAmharic ? 'ስለ ማኅበሩ' : 'About SACCO';
  String get navProfile => isAmharic ? 'የግል መረጃ' : 'Profile';
  String get navAdmin => isAmharic ? 'አስተዳዳሪ' : 'Admin';

  // Home
  String get hello => isAmharic ? 'ሰላም፣' : 'Hello,';
  String get regularSavings => isAmharic ? 'መደበኛ የቁጠባ ሂሳብ (Regular Savings)' : 'Regular Savings Account';
  String get sharesLabel => isAmharic ? 'ዕጣ/ሼር' : 'Shares';
  String get loanCapacityLabel => isAmharic ? 'የብድር አቅም' : 'Loan Capacity';
  String get quickServices => isAmharic ? 'ፈጣን አገልግሎቶች' : 'Quick Services';
  String get depositSavings => isAmharic ? 'ቁጠባ ክፈል' : 'Deposit Savings';
  String get buyShares => isAmharic ? 'ሼር ግዛ' : 'Buy Shares';
  String get payRegistration => isAmharic ? 'መመዝገቢያ ክፈል' : 'Pay Registration';
  String get repayLoan => isAmharic ? 'ብድር መልስ' : 'Repay Loan';
  String get close => isAmharic ? 'ዝጋ' : 'Close';
  String get submitReceipt => isAmharic ? 'ደረሰኝ ላክ (Submit)' : 'Submit Receipt';
}
