import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  final _amountCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  final _guarantorCtrl = TextEditingController();
  int _selectedMonths = 12;
  String _loanType = 'መደበኛ ብድር (Regular Loan)';

  @override
  void dispose() {
    _amountCtrl.dispose();
    _purposeCtrl.dispose();
    _guarantorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAm = provider.isAmharic;
    final user = provider.currentUser!;
    final fmt = NumberFormat('#,##0.00', 'en_US');

    final double enteredAmount = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
    final calc = provider.calculateLoan(enteredAmount, _selectedMonths);
    final myLoans = provider.loanRequests.where((l) => l.memberId == user.id).toList();

    return Scaffold(
      appBar: AppBar(title: Text(strings.navLoans)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Eligibility Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAm ? 'ከፍተኛ የብድር አቅም (3x)' : 'Max Loan Capacity (3x)',
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${fmt.format(user.loanCapacity3x)} ETB',
                        style: const TextStyle(
                          color: AppTheme.success,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        isAm ? 'ቀሪ ያልተከፈለ ብድር' : 'Remaining Loan',
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${fmt.format(user.remainingLoan)} ETB',
                        style: const TextStyle(
                          color: AppTheme.danger,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Loan Calculator & Application Form
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isAm ? 'የብድር ማስያ እና ጥያቄ ማቅረቢያ' : 'Loan Calculator & Application',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.gold),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _loanType,
                    decoration: InputDecoration(
                      labelText: isAm ? 'የብድር አይነት' : 'Loan Type',
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'መደበኛ ብድር (Regular Loan)',
                        child: Text(isAm ? 'መደበኛ ብድር (Regular)' : 'Regular Loan'),
                      ),
                      DropdownMenuItem(
                        value: 'የንግድ ብድር (Business Loan)',
                        child: Text(isAm ? 'የንግድ ብድር (Business)' : 'Business Loan'),
                      ),
                      DropdownMenuItem(
                        value: 'አስቸኳይ ብድር (Emergency Loan)',
                        child: Text(isAm ? 'አስቸኳይ ብድር (Emergency)' : 'Emergency Loan'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _loanType = v!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: isAm ? 'የሚጠየቀው የብድር መጠን (ብር)' : 'Requested Amount (ETB)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _selectedMonths,
                    decoration: InputDecoration(
                      labelText: isAm ? 'የመመለሻ ጊዜ (በወራት)' : 'Repayment Period (Months)',
                    ),
                    items: [6, 12, 18, 24, 36]
                        .map((m) => DropdownMenuItem(
                              value: m,
                              child: Text(isAm ? '$m ወራት' : '$m Months'),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedMonths = v ?? 12),
                  ),
                  const SizedBox(height: 14),

                  // Live Calculation Box
                  if (enteredAmount > 0)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.cardNavyLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.gold.withOpacity(0.3)),
                      ),
                      child: Column(
                        children: [
                          _CalcRow(
                            isAm ? 'ወርሃዊ ክፍያ:' : 'Monthly Payment:',
                            '${fmt.format(calc['monthlyPayment'])} ETB',
                          ),
                          _CalcRow(
                            isAm ? 'ጠቅላላ ወለድ (12%/ዓመት):' : 'Total Interest (12%/yr):',
                            '${fmt.format(calc['totalInterest'])} ETB',
                          ),
                          _CalcRow(
                            isAm ? 'ጠቅላላ ተመላሽ ገንዘብ:' : 'Total Return:',
                            '${fmt.format(calc['totalReturn'])} ETB',
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _purposeCtrl,
                    decoration: InputDecoration(
                      labelText: isAm ? 'የብድሩ ዓላማ' : 'Purpose of Loan',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _guarantorCtrl,
                    decoration: InputDecoration(
                      labelText: isAm ? 'የዋስ (Guarantor) መለያ ቁጥር ወይም ስም' : 'Guarantor Member ID or Name',
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (enteredAmount <= 0) return;
                      if (enteredAmount > user.loanCapacity3x) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isAm
                                  ? 'የጠየቁት ብድር ከብድር አቅምዎ (${fmt.format(user.loanCapacity3x)} ብር) ይበልጣል!'
                                  : 'Requested amount exceeds your 3x capacity!',
                            ),
                            backgroundColor: AppTheme.danger,
                          ),
                        );
                        return;
                      }
                      if (_purposeCtrl.text.trim().isEmpty || _guarantorCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isAm ? 'እባክዎ የብድሩን ዓላማ እና ዋስ ያስገቡ' : 'Enter loan purpose and guarantor',
                            ),
                            backgroundColor: AppTheme.danger,
                          ),
                        );
                        return;
                      }

                      provider.submitLoanRequest(
                        loanType: _loanType,
                        amount: enteredAmount,
                        months: _selectedMonths,
                        purpose: _purposeCtrl.text.trim(),
                        guarantorId: _guarantorCtrl.text.trim(),
                      );
                      _amountCtrl.clear();
                      _purposeCtrl.clear();
                      _guarantorCtrl.clear();
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isAm ? 'የብድር ጥያቄዎ ለአስተዳዳሪ ተልኳል!' : 'Loan application submitted!',
                          ),
                          backgroundColor: AppTheme.success,
                        ),
                      );
                    },
                    child: Text(isAm ? 'የብድር ጥያቄ አቅርብ' : 'Submit Loan Request'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Loan History
          Text(
            isAm ? 'የብድር ጥያቄዎች ታሪክ' : 'My Loan Applications',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (myLoans.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  isAm ? 'እስካሁን የቀረበ የብድር ጥያቄ የለም' : 'No loan requests yet',
                  style: const TextStyle(color: AppTheme.textMuted),
                ),
              ),
            )
          else
            ...myLoans.map(
              (l) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(
                    l.isApproved ? Icons.check_circle : Icons.pending_actions_rounded,
                    color: l.isApproved ? AppTheme.success : AppTheme.gold,
                  ),
                  title: Text('${l.loanType} - ${fmt.format(l.amount)} ETB'),
                  subtitle: Text(
                    '${l.months} ${isAm ? 'ወራት' : 'mos'} | ${isAm ? 'ወርሃዊ:' : 'Monthly:'} ${fmt.format(l.monthlyPayment)}',
                  ),
                  trailing: Text(
                    l.isApproved ? (isAm ? 'ጸድቋል' : 'Approved') : (isAm ? 'በመጠባበቅ ላይ' : 'Pending'),
                    style: TextStyle(
                      color: l.isApproved ? AppTheme.success : AppTheme.gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CalcRow extends StatelessWidget {
  final String label;
  final String val;
  final bool isBold;

  const _CalcRow(this.label, this.val, {this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          Text(
            val,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: isBold ? AppTheme.gold : AppTheme.textWhite,
            ),
          ),
        ],
      ),
    );
  }
}
