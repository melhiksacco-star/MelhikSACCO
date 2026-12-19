import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sacco_models.dart';
import '../services/sacco_provider.dart';
import '../utils/format_utils.dart';
import '../widgets/member_header_banner.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});
  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  final _amountCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  final _extGuarantorCtrl = TextEditingController();

  String? _selectedLoanKey;
  int _months = 12;
  bool _isSocietyGuarantor = true;
  String? _selectedGuarantorId;

  static const List<Map<String, dynamic>> _loanProducts = [
    {
      'key': 'regular',
      'labelAm': 'መደበኛ ብድር (Regular Loan) - 12.0% ወለድ | እስከ 3x',
      'labelEn': 'Regular Loan - 12.0% Interest | Up to 3x',
      'name': 'መደበኛ ብድር | Regular Loan',
      'rate': 12.0,
      'multiplier': 3.0,
    },
    {
      'key': 'emergency',
      'labelAm': 'አስቸኳይ ብድር (Emergency Loan) - 12.5% ወለድ | እስከ 3x',
      'labelEn': 'Emergency Loan - 12.5% Interest | Up to 3x',
      'name': 'አስቸኳይ ብድር | Emergency Loan',
      'rate': 12.5,
      'multiplier': 3.0,
    },
    {
      'key': 'business',
      'labelAm': 'የንግድ ማስፋፊያ ብድር (Business Expansion) - 13.0% ወለድ | እስከ 2x',
      'labelEn': 'Business Expansion Loan - 13.0% Interest | Up to 2x',
      'name': 'የንግድ ማስፋፊያ ብድር | Business Expansion',
      'rate': 13.0,
      'multiplier': 2.0,
    },
    {
      'key': 'vehicle',
      'labelAm': 'የመኪና መግዣ ብድር (Vehicle Loan) - 13.5% ወለድ | እስከ 2x',
      'labelEn': 'Vehicle Loan - 13.5% Interest | Up to 2x',
      'name': 'የመኪና መግዣ ብድር | Vehicle Loan',
      'rate': 13.5,
      'multiplier': 2.0,
    },
    {
      'key': 'housing',
      'labelAm': 'የቤት መግዣ/መስሪያ ብድር (Housing Loan) - 14.0% ወለድ | እስከ 2x',
      'labelEn': 'Housing Loan - 14.0% Interest | Up to 2x',
      'name': 'የቤት መግዣ/መስሪያ ብድር | Housing Loan',
      'rate': 14.0,
      'multiplier': 2.0,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final user = provider.currentUser;
    final isAm = provider.isAmharic;

    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF0D1117),
        body: Center(child: Text(isAm ? 'መረጃ አልተገኘም' : 'No user data', style: const TextStyle(color: Colors.white70))),
      );
    }

    Map<String, dynamic>? activeProduct;
    if (_selectedLoanKey != null) {
      activeProduct = _loanProducts.firstWhere((p) => p['key'] == _selectedLoanKey);
    }

    final double rate = activeProduct != null ? (activeProduct['rate'] as double) : 12.0;
    final double multiplier = activeProduct != null ? (activeProduct['multiplier'] as double) : 3.0;
    final double maxAllowed = user.savings * multiplier;

    final rawInput = _amountCtrl.text.replaceAll(',', '').trim();
    final double enteredAmount = double.tryParse(rawInput) ?? 0.0;
    final bool exceedsLimit = activeProduct != null && enteredAmount > maxAllowed;

    final calc = provider.calculateLoan(enteredAmount > 0 ? enteredAmount : 0.0, _months, rate);

    final eligibleGuarantors = provider.members
        .where((m) => m.isApproved && m.id != user.id)
        .toList();

    MemberModel? selectedGuarantor;
    if (_isSocietyGuarantor && _selectedGuarantorId != null) {
      try {
        selectedGuarantor = eligibleGuarantors.firstWhere((m) => m.id == _selectedGuarantorId);
      } catch (_) {}
    }

    final incomingGuarantorRequests = provider.loanRequests
        .where((l) => l.guarantorId.toUpperCase() == user.id.toUpperCase())
        .toList()
        .reversed
        .toList();

    final myLoans = provider.loanRequests
        .where((l) => l.memberId.toUpperCase() == user.id.toUpperCase())
        .toList()
        .reversed
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        foregroundColor: const Color(0xFFE5B822),
        title: Text(isAm ? 'የብድር አገልግሎት' : 'Loan Services'),
        actions: [
          TextButton.icon(
            onPressed: provider.toggleLanguage,
            icon: const Icon(Icons.language, color: Color(0xFFE5B822), size: 18),
            label: Text(isAm ? 'EN' : 'አማ', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MemberHeaderBanner(member: user),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF161B22),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade800),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${isAm ? "የብድር መለያ" : "Loan ID"}: ${user.loanAccountId}',
                      style: const TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 12)),
                  Text('${isAm ? "ቁጠባ" : "Savings"}: ${FormatUtils.money(user.savings)} ETB',
                      style: const TextStyle(color: Color(0xFF3FB950), fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (incomingGuarantorRequests.isNotEmpty) ...[
              Text(
                isAm ? 'ለእርስዎ የቀረቡ የዋስትና ጥያቄዎች' : 'Incoming Guarantor Requests',
                style: const TextStyle(color: Color(0xFFE5B822), fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...incomingGuarantorRequests.map((req) {
                final isPending = req.guarantorStatus == 'pending';
                final isApproved = req.guarantorStatus == 'approved';
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isPending ? const Color(0xFFE5B822) : (isApproved ? const Color(0xFF0F6B4B) : Colors.redAccent),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAm
                            ? 'አባል ${req.memberName} (${req.memberId}) ለ${FormatUtils.money(req.amount)} ብር (${req.loanType}) ዋስ እንዲሆኗቸው ጠይቀዋል'
                            : 'Member ${req.memberName} (${req.memberId}) requested guarantee for ${FormatUtils.money(req.amount)} ETB',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${isAm ? "ጊዜ" : "Period"}: ${req.months} ${isAm ? "ወራት" : "Mo"} | ${isAm ? "ወለድ" : "Rate"}: ${req.interestRate}% | ${req.date}',
                        style: const TextStyle(color: Colors.white60, fontSize: 11.5),
                      ),
                      const SizedBox(height: 8),
                      if (isPending)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent)),
                              onPressed: () => provider.respondToGuarantorRequest(req.id, false),
                              icon: const Icon(Icons.close, size: 16),
                              label: Text(isAm ? 'ሽር (Reject)' : 'Reject'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
                              onPressed: () => provider.respondToGuarantorRequest(req.id, true),
                              icon: const Icon(Icons.check, size: 16),
                              label: Text(isAm ? 'ዋስትናውን አጽድቅ' : 'Approve'),
                            ),
                          ],
                        )
                      else
                        Text(
                          isApproved
                              ? (isAm ? 'ሁኔታ: ዋስትናውን አጽድቀዋል ✓' : 'Status: Approved ✓')
                              : (isAm ? 'ሁኔታ: ዋስትናውን ሽረዋል ✕' : 'Status: Rejected ✕'),
                          style: TextStyle(
                            color: isApproved ? const Color(0xFF3FB950) : Colors.redAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF161B22),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade800),
              ),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
isAm ? 'አዲስ የብድር ጥያቄ' : 'New Loan Request',
style: const TextStyle(color: Color(0xFFE5B822), fontSize: 15, fontWeight: FontWeight.bold),
),
const SizedBox(height: 12),
DropdownButtonFormField(
isExpanded: true,
dropdownColor: const Color(0xFF161B22),
style: const TextStyle(color: Colors.white, fontSize: 12.5),
value: _selectedLoanKey,
hint: Text(isAm ? 'ምረጡ... (የብድር አይነት)' : 'Select... (Loan Type)', style: const TextStyle(color: Colors.white70)),
items: _loanProducts
.map((p) => DropdownMenuItem(
value: p['key'] as String,
child: Text(isAm ? p['labelAm'] as String : p['labelEn'] as String, overflow: TextOverflow.ellipsis),
))
.toList(),
onChanged: (v) => setState(() => _selectedLoanKey = v),
decoration: InputDecoration(
labelText: isAm ? 'የብድር አይነት' : 'Loan Type',
labelStyle: const TextStyle(color: Color(0xFFE5B822)),
border: const OutlineInputBorder(),
),
),
if (activeProduct != null) ...[
const SizedBox(height: 10),
Container(
padding: const EdgeInsets.all(10),
decoration: BoxDecoration(
color: const Color(0xFF0D1117),
borderRadius: BorderRadius.circular(8),
border: Border.all(color: const Color(0xFF0F6B4B)),
),
child: Column(
children: [
_calcRow(isAm ? 'ዓመታዊ የወለድ መጠን:' : 'Annual Interest Rate:', '${rate.toStringAsFixed(1)}%'),
_calcRow(
isAm ? 'የሚፈቀድልዎ ከፍተኛ ብድር (${multiplier.toInt()}x):' : 'Max Allowed Loan (${multiplier.toInt()}x):',
'${FormatUtils.money(maxAllowed)} ETB',
),
],
),
),
],
const SizedBox(height: 12),
                  TextField(
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(color: Colors.white),
                    onChanged: (String _) => setState(() {}),
decoration: InputDecoration(
labelText: isAm ? 'የብድር መጠን (ETB)' : 'Loan Amount (ETB)',
hintText: activeProduct != null ? '${isAm ? "ከፍተኛ" : "Max"}: ${FormatUtils.money(maxAllowed)}' : '0.00',
hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
labelStyle: const TextStyle(color: Color(0xFFE5B822)),
errorText: exceedsLimit
? (isAm
? 'ከሚፈቀድልዎ (${FormatUtils.money(maxAllowed)} ብር / ${multiplier.toInt()}x) በላይ ማስገባት አይችሉም!'
: 'Cannot exceed your ${multiplier.toInt()}x limit (${FormatUtils.money(maxAllowed)} ETB)!')
: null,
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 12),
DropdownButtonFormField(
dropdownColor: const Color(0xFF161B22),
style: const TextStyle(color: Colors.white, fontSize: 13),
value: _months,
items: [6, 12, 18, 24, 36, 48, 60]
.map((m) => DropdownMenuItem(value: m, child: Text('$m ${isAm ? "ወራት" : "Months"}')))
.toList(),
onChanged: (v) => setState(() => _months = v!),
decoration: InputDecoration(
labelText: isAm ? 'የመክፈያ ጊዜ (ወራት)' : 'Repayment Period',
labelStyle: const TextStyle(color: Color(0xFFE5B822)),
border: const OutlineInputBorder(),
),
),
if (activeProduct != null && enteredAmount > 0 && !exceedsLimit) ...[
const SizedBox(height: 10),
Container(
padding: const EdgeInsets.all(10),
decoration: BoxDecoration(color: const Color(0xFF0D1117), borderRadius: BorderRadius.circular(8)),
child: Column(
children: [
_calcRow(isAm ? 'ወርሃዊ ክፍያ:' : 'Monthly Payment:', '${FormatUtils.money(calc['monthlyPayment']!)} ETB'),
_calcRow(isAm ? 'ጠቅላላ ወለድ ($rate%):' : 'Total Interest ($rate%):', '${FormatUtils.money(calc['totalInterest']!)} ETB'),
_calcRow(isAm ? 'ጠቅላላ ተመላሽ:' : 'Total Return:', '${FormatUtils.money(calc['totalReturn']!)} ETB'),
],
),
),
],
const SizedBox(height: 12),
TextField(
controller: _purposeCtrl,
style: const TextStyle(color: Colors.white),
decoration: InputDecoration(
labelText: isAm ? 'የብድሩ ዓላማ' : 'Loan Purpose',
labelStyle: const TextStyle(color: Color(0xFFE5B822)),
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 14),
Text(
isAm ? 'የዋስትና መረጃ (Guarantor)' : 'Guarantor Information',
style: const TextStyle(color: Color(0xFFE5B822), fontSize: 13, fontWeight: FontWeight.bold),
),
const SizedBox(height: 6),
Row(
children: [
Expanded(
child: ChoiceChip(
label: Text(isAm ? 'የማኅበሩ አባል' : 'Society Member'),
selected: _isSocietyGuarantor,
selectedColor: const Color(0xFF0F6B4B),
labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
onSelected: (bool _) => setState(() => _isSocietyGuarantor = true),
),
),
const SizedBox(width: 8),
Expanded(
child: ChoiceChip(
label: Text(isAm ? 'ሌላ ዋስ / ንብረት' : 'External / Collateral'),
selected: !_isSocietyGuarantor,
selectedColor: const Color(0xFF0F6B4B),
labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
onSelected: (bool _) => setState(() {
_isSocietyGuarantor = false;
_selectedGuarantorId = null;
}),
),
),
],
),
const SizedBox(height: 10),
if (_isSocietyGuarantor) ...[
DropdownButtonFormField(
isExpanded: true,
dropdownColor: const Color(0xFF161B22),
style: const TextStyle(color: Colors.white, fontSize: 12.5),
value: _selectedGuarantorId,
hint: Text(isAm ? 'ምረጡ... (የዋስ መለያ ቁጥር)' : 'Select... (Guarantor ID)', style: const TextStyle(color: Colors.white60)),
items: eligibleGuarantors
.map((m) => DropdownMenuItem(
value: m.id,
child: Text('${m.id} - ${m.fullNameAm.isNotEmpty ? m.fullNameAm : m.fullNameEn}', overflow: TextOverflow.ellipsis),
))
.toList(),
onChanged: (v) => setState(() => _selectedGuarantorId = v),
decoration: InputDecoration(
labelText: isAm ? 'የዋስ መለያ ቁጥር (Member ID)' : 'Guarantor Member ID',
labelStyle: const TextStyle(color: Color(0xFFE5B822)),
border: const OutlineInputBorder(),
),
),
if (selectedGuarantor != null) ...[
const SizedBox(height: 10),
Container(
width: double.infinity,
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: const Color(0xFF0D1117),
borderRadius: BorderRadius.circular(10),
border: Border.all(color: const Color(0xFFE5B822).withValues(alpha: 0.6)),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
isAm ? 'የተመረጠው ዋስ ሙሉ መረጃ፦' : 'Selected Guarantor Full Details:',
style: const TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 12),
),
const Divider(color: Colors.white24),
_calcRow(isAm ? 'መለያ (ID):' : 'ID:', selectedGuarantor.id),
_calcRow(isAm ? 'ሙሉ ስም:' : 'Full Name:', '${selectedGuarantor.fullNameAm} (${selectedGuarantor.fullNameEn})'),
_calcRow(isAm ? 'ስልክ ቁጥር:' : 'Phone:', '+251 ${selectedGuarantor.phone}'),
_calcRow(isAm ? 'ጾታ / ዕድሜ:' : 'Sex / Age:', '${selectedGuarantor.genderAm} / ${selectedGuarantor.age}'),
_calcRow(isAm ? 'አድራሻ:' : 'Address:', selectedGuarantor.fullAddressAm),
_calcRow(isAm ? 'የሥራ ዘርፍ:' : 'Occupation:', selectedGuarantor.occupation),
_calcRow(isAm ? 'ጠቅላላ ቁጠባ:' : 'Total Savings:', '${FormatUtils.money(selectedGuarantor.savings)} ETB'),
_calcRow(isAm ? 'የዋስትና አቅም (3x):' : 'Guarantee Limit:', '${FormatUtils.money(selectedGuarantor.loanCapacity3x)} ETB'),
],
),
),
],
] else
TextField(
controller: _extGuarantorCtrl,
style: const TextStyle(color: Colors.white),
decoration: InputDecoration(
labelText: isAm ? 'የዋሱ ስም ወይም የንብረት መያዣ ዝርዝር' : 'Guarantor Name or Collateral Details',
labelStyle: const TextStyle(color: Color(0xFFE5B822)),
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 16),
SizedBox(
width: double.infinity,
height: 48,
child: ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFF0F6B4B),
foregroundColor: const Color(0xFFE5B822),
side: const BorderSide(color: Color(0xFFE5B822), width: 1.2),
),
onPressed: () {
if (activeProduct == null) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text(isAm ? 'እባክዎ መጀመሪያ የብድር አይነት ይምረጡ!' : 'Please select a loan type first!'), backgroundColor: Colors.redAccent),
);
return;
}
if (enteredAmount <= 0 || exceedsLimit) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(isAm
? 'እባክዎ ከ${FormatUtils.money(maxAllowed)} ብር (${multiplier.toInt()}x) ያልበለጠ ትክክለኛ መጠን ያስገቡ!'
: 'Please enter a valid amount not exceeding ${FormatUtils.money(maxAllowed)} ETB!'),
backgroundColor: Colors.redAccent,
),
);
return;
}
final gId = _isSocietyGuarantor ? (_selectedGuarantorId ?? '') : _extGuarantorCtrl.text.trim();
if (gId.isEmpty) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text(isAm ? 'እባክዎ ዋስ ይምረጡ!' : 'Please select a guarantor!'), backgroundColor: Colors.redAccent),
);
return;
}
provider.submitLoanRequest(
loanType: activeProduct['name'] as String,
interestRate: rate,
amount: enteredAmount,
months: _months,
purpose: _purposeCtrl.text.trim().isEmpty ? 'General' : _purposeCtrl.text.trim(),
guarantorId: gId,
);
_amountCtrl.clear();
_purposeCtrl.clear();
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(_isSocietyGuarantor
? (isAm ? 'ጥያቄው ለዋሱ ($gId) ማጽደቂያ ተልኳል!' : 'Request sent to guarantor ($gId) for approval!')
: (isAm ? 'የብድር ጥያቄዎ ለአስተዳዳሪ ተልኳል!' : 'Loan request submitted to admin!')),
),
);
},
child: Text(isAm ? 'የብድር ጥያቄ ላክ' : 'Submit Loan Request', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
),
),
],
),
),
const SizedBox(height: 18),
Text(
isAm ? 'የእርስዎ የብድር ጥያቄዎች ታሪክ' : 'Your Loan Requests History',
style: const TextStyle(color: Color(0xFFE5B822), fontSize: 14, fontWeight: FontWeight.bold),
),
const SizedBox(height: 8),
if (myLoans.isEmpty)
Text(isAm ? 'እስካሁን የብድር ጥያቄ የለም' : 'No loan requests yet', style: const TextStyle(color: Colors.white60))
else
...myLoans.map((l) {
String statusText;
Color statusColor;
if (l.isApproved) {
statusText = isAm ? 'በአስተዳዳሪ ጸድቋል ✓' : 'Approved by Admin ✓';
statusColor = const Color(0xFF3FB950);
} else if (l.guarantorStatus == 'rejected') {
statusText = isAm ? 'በዋስ ተሽሯል ✕' : 'Rejected by Guarantor ✕';
statusColor = Colors.redAccent;
} else if (l.guarantorStatus == 'pending') {
statusText = isAm ? 'የዋስ ማረጋገጫ በመጠባበቅ ላይ...' : 'Waiting Guarantor Approval...';
statusColor = Colors.orangeAccent;
} else {
statusText = isAm ? 'የአስተዳዳሪ ማረጋገጫ በመጠባበቅ ላይ...' : 'Waiting Admin Approval...';
statusColor = const Color(0xFFE5B822);
}
return Card(
color: const Color(0xFF161B22),
margin: const EdgeInsets.only(bottom: 8),
child: ListTile(
title: Text('${l.loanType} - ${FormatUtils.money(l.amount)} ETB (${l.interestRate}%)',
style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
subtitle: Text('${isAm ? "ዋስ" : "Guarantor"}: ${l.guarantorId} | ${l.months} ${isAm ? "ወራት" : "Mo"}\n$statusText',
style: TextStyle(color: statusColor, fontSize: 12)),
isThreeLine: true,
),
);
}),
],
),
),
);
}
Widget _calcRow(String k, String v) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 3),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(k, style: const TextStyle(color: Colors.white70, fontSize: 12)),
Flexible(child: Text(v, textAlign: TextAlign.end, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12))),
],
),
);
}
}

