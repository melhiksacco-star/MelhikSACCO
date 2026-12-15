import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sacco_models.dart';
import '../services/sacco_provider.dart';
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

  String _loanType = 'መደበኛ ብድር | Regular Loan';
  int _months = 12;
  bool _isSocietyGuarantor = true;
  String? _selectedGuarantorId;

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

    final maxAllowed = user.loanCapacity3x;
    final enteredAmount = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
    final exceedsLimit = enteredAmount > maxAllowed;
    final calc = provider.calculateLoan(enteredAmount > 0 ? enteredAmount : 0.0, _months);

    // የማኅበሩ ሌሎች የጸደቁ አባላት (ለዋስትና Dropdown)
    final eligibleGuarantors = provider.members
        .where((m) => m.isApproved && m.id != user.id)
        .toList();

    MemberModel? selectedGuarantor;
    if (_isSocietyGuarantor && _selectedGuarantorId != null) {
      try {
        selectedGuarantor = eligibleGuarantors.firstWhere((m) => m.id == _selectedGuarantorId);
      } catch (_) {}
    }

    // ለዚህ አባል የመጡ የዋስትና ጥያቄዎች
    final incomingGuarantorRequests = provider.loanRequests
        .where((l) => l.guarantorId.toUpperCase() == user.id.toUpperCase())
        .toList()
        .reversed
        .toList();

    // የአባሉ የራሱ የብድር ጥያቄዎች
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
            label: Text(isAm ? 'English' : 'አማርኛ', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          MemberHeaderBanner(member: user),
          const SizedBox(height: 14),

          // 1. ለእርስዎ የመጡ የዋስትና ጥያቄዎች (Approval / Rejection Inbox)
          if (incomingGuarantorRequests.isNotEmpty) ...[
            Text(
              isAm ? 'ለእርስዎ የቀረቡ የዋስትና ጥያቄዎች' : 'Incoming Guarantor Requests',
              style: const TextStyle(color: Color(0xFFE5B822), fontSize: 14.5, fontWeight: FontWeight.bold),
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
                          ? 'አባል ${req.memberName} (${req.memberId}) ለ${req.amount.toStringAsFixed(2)} ብር ብድር ዋስ እንዲሆኗቸው ጠይቀዋል'
                          : 'Member ${req.memberName} (${req.memberId}) requested you as guarantor for ${req.amount.toStringAsFixed(2)} ETB',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${isAm ? "የብድር ጊዜ" : "Duration"}: ${req.months} ${isAm ? "ወራት" : "Months"} | ${isAm ? "ቀን" : "Date"}: ${req.date}',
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

          // 2. የብድር መጠየቂያ ቅጽ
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
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1117),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF0F6B4B)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isAm ? 'ከፍተኛ የብድር አቅምዎ (3x ቁጠባ):' : 'Max Loan Capacity (3x Savings):',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        '${maxAllowed.toStringAsFixed(2)} ${isAm ? "ብር" : "ETB"}',
                        style: const TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  dropdownColor: const Color(0xFF161B22),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  value: _loanType,
                  items: const [
                    DropdownMenuItem(value: 'መደበኛ ብድር | Regular Loan', child: Text('መደበኛ ብድር | Regular Loan')),
                    DropdownMenuItem(value: 'አስቸኳይ ብድር | Emergency Loan', child: Text('አስቸኳይ ብድር | Emergency Loan')),
                    DropdownMenuItem(value: 'የንግድ ብድር | Business Loan', child: Text('የንግድ ብድር | Business Loan')),
                  ],
                  onChanged: (v) => setState(() => _loanType = v!),
                  decoration: InputDecoration(
                    labelText: isAm ? 'የብድር አይነት' : 'Loan Type',
                    labelStyle: const TextStyle(color: Color(0xFFE5B822)),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: isAm ? 'የብድር መጠን (ብር)' : 'Loan Amount (ETB)',
                    labelStyle: const TextStyle(color: Color(0xFFE5B822)),
errorText: exceedsLimit
? (isAm
? 'ካለዎት ቁጠባ 3 እጥፍ (${maxAllowed.toStringAsFixed(2)} ብር) በላይ ማስገባት አይችሉም!'
: 'Cannot exceed 3x your savings (${maxAllowed.toStringAsFixed(2)} ETB)!')
: null,
border: const OutlineInputBorder(),
),
),
const SizedBox(height: 12),
DropdownButtonFormField(
dropdownColor: const Color(0xFF161B22),
style: const TextStyle(color: Colors.white, fontSize: 13),
value: _months,
items: [6, 12, 18, 24, 36]
.map((m) => DropdownMenuItem(value: m, child: Text('$m ${isAm ? "ወራት" : "Months"}')))
.toList(),
onChanged: (v) => setState(() => _months = v!),
decoration: InputDecoration(
labelText: isAm ? 'የመክፈያ ጊዜ (ወራት)' : 'Repayment Period',
labelStyle: const TextStyle(color: Color(0xFFE5B822)),
border: const OutlineInputBorder(),
),
),
if (enteredAmount > 0 && !exceedsLimit) ...[
const SizedBox(height: 10),
Container(
padding: const EdgeInsets.all(10),
decoration: BoxDecoration(color: const Color(0xFF0D1117), borderRadius: BorderRadius.circular(8)),
child: Column(
children: [
_calcRow(isAm ? 'ወርሃዊ ክፍያ:' : 'Monthly Payment:', '${calc['monthlyPayment']!.toStringAsFixed(2)} ETB'),
_calcRow(isAm ? 'ጠቅላላ ወለድ (12%):' : 'Total Interest:', '${calc['totalInterest']!.toStringAsFixed(2)} ETB'),
_calcRow(isAm ? 'ጠቅላላ ተመላሽ:' : 'Total Return:', '${calc['totalReturn']!.toStringAsFixed(2)} ETB'),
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
// የዋስትና ምርጫ (ከማኅበሩ አባል Dropdown ወይም ከውጭ)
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
selected: isSocietyGuarantor,
selectedColor: const Color(0xFF0F6B4B),
labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
onSelected: () => setState(() => _isSocietyGuarantor = true),
),
),
const SizedBox(width: 8),
Expanded(
child: ChoiceChip(
label: Text(isAm ? 'ሌላ ዋስ / ንብረት' : 'External / Collateral'),
selected: !isSocietyGuarantor,
selectedColor: const Color(0xFF0F6B4B),
labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
onSelected: () => setState(() {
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
dropdownColor: const Color(0xFF161B22),
style: const TextStyle(color: Colors.white, fontSize: 13),
value: _selectedGuarantorId,
hint: Text(isAm ? 'ዋስ የሚሆን አባል በመለያ ይምረጡ...' : 'Select Guarantor by ID...', style: const TextStyle(color: Colors.white60)),
items: eligibleGuarantors
.map((m) => DropdownMenuItem(
value: m.id,
child: Text('${m.id} - ${m.fullNameAm.isNotEmpty ? m.fullNameAm : m.fullNameEn}'),
))
.toList(),
onChanged: (v) => setState(() => _selectedGuarantorId = v),
decoration: InputDecoration(
labelText: isAm ? 'የዋስ መለያ ቁጥር (Member ID)' : 'Guarantor Member ID',
labelStyle: const TextStyle(color: Color(0xFFE5B822)),
border: const OutlineInputBorder(),
),
),
// የዋሱ ሙሉ መረጃ ከስር ይወጣል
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
_calcRow(isAm ? 'ስልክ ቁጥር:' : 'Phone:', selectedGuarantor.phone),
_calcRow(isAm ? 'ጾታ / ዕድሜ:' : 'Sex / Age:', '${selectedGuarantor.genderAm} / ${selectedGuarantor.age}'),
_calcRow(isAm ? 'አድራሻ:' : 'Address:', selectedGuarantor.fullAddressAm),
_calcRow(isAm ? 'የሥራ ዘርፍ:' : 'Occupation:', selectedGuarantor.occupation),
_calcRow(isAm ? 'ጠቅላላ ቁጠባ:' : 'Total Savings:', '${selectedGuarantor.savings.toStringAsFixed(2)} ETB'),
_calcRow(isAm ? 'የዋስትና አቅም (3x):' : 'Guarantee Capacity:', '${selectedGuarantor.loanCapacity3x.toStringAsFixed(2)} ETB'),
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
if (enteredAmount <= 0 || exceedsLimit) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(isAm
? 'እባክዎ ትክክለኛ የብድር መጠን (ከ3x ቁጠባ ያልበለጠ) ያስገቡ!'
: 'Please enter a valid amount not exceeding 3x your savings!'),
backgroundColor: Colors.redAccent,
),
);
return;
}
final gId = _isSocietyGuarantor ? (_selectedGuarantorId ?? '') : _extGuarantorCtrl.text.trim();
if (gId.isEmpty) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(isAm ? 'እባክዎ ዋስ ይምረጡ!' : 'Please select a guarantor!'),
backgroundColor: Colors.redAccent,
),
);
return;
}
provider.submitLoanRequest(
loanType: _loanType,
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
title: Text('${l.loanType} - ${l.amount.toStringAsFixed(2)} ETB', style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold)),
subtitle: Text('${isAm ? "ዋስ" : "Guarantor"}: ${l.guarantorId} | ${l.months} ${isAm ? "ወራት" : "Mo"}\n$statusText', style: TextStyle(color: statusColor, fontSize: 12)),
isThreeLine: true,
),
);
}),
],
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

