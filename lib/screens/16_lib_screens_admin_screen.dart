import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/sacco_models.dart';
import '../services/export_service.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  void _showAddExpenseDialog(BuildContext context) {
    final provider = context.read<SaccoProvider>();
    final isAm = provider.isAmharic;
    final reasonCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final spentByCtrl = TextEditingController(text: provider.currentUser?.fullName ?? 'Admin');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardNavy,
        title: Text(
          isAm ? 'አዲስ ወጪ መዝግብ' : 'Record New Expense',
          style: const TextStyle(color: AppTheme.gold, fontSize: 17),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reasonCtrl,
              decoration: InputDecoration(labelText: isAm ? 'የወጪው ምክንያት' : 'Expense Reason'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: isAm ? 'መጠን (ብር)' : 'Amount (ETB)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: spentByCtrl,
              decoration: InputDecoration(labelText: isAm ? 'ወጪውን ያደረገው' : 'Spent By'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isAm ? 'ዝጋ' : 'Close', style: const TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
              if (amt <= 0 || reasonCtrl.text.trim().isEmpty) return;
              provider.addExpense(reasonCtrl.text.trim(), amt, spentByCtrl.text.trim());
              Navigator.pop(ctx);
            },
            child: Text(isAm ? 'መዝግብ' : 'Save'),
          ),
        ],
      ),
    );
  }

  void _showEditMemberDialog(BuildContext context, MemberModel member) {
    final provider = context.read<SaccoProvider>();
    final isAm = provider.isAmharic;
    final fields = <String, TextEditingController>{
      'firstName': TextEditingController(text: member.firstName),
      'fatherName': TextEditingController(text: member.fatherName),
      'grandFatherName': TextEditingController(text: member.grandFatherName),
      'faydaFan': TextEditingController(text: member.faydaFan),
      'phone': TextEditingController(text: member.phone),
      'dob': TextEditingController(text: member.dob),
      'age': TextEditingController(text: member.age.toString()),
      'gender': TextEditingController(text: member.gender),
      'address': TextEditingController(text: member.address),
      'occupation': TextEditingController(text: member.occupation),
      'firstNameAm': TextEditingController(text: member.firstNameAm),
      'fatherNameAm': TextEditingController(text: member.fatherNameAm),
      'grandFatherNameAm': TextEditingController(text: member.grandFatherNameAm),
      'firstNameEn': TextEditingController(text: member.firstNameEn),
      'fatherNameEn': TextEditingController(text: member.fatherNameEn),
      'grandFatherNameEn': TextEditingController(text: member.grandFatherNameEn),
      'dobGregorian': TextEditingController(text: member.dobGregorian),
      'dobEthiopian': TextEditingController(text: member.dobEthiopian),
      'cityAm': TextEditingController(text: member.cityAm),
      'cityEn': TextEditingController(text: member.cityEn),
      'subCityAm': TextEditingController(text: member.subCityAm),
      'subCityEn': TextEditingController(text: member.subCityEn),
      'woredaAm': TextEditingController(text: member.woredaAm),
      'woredaEn': TextEditingController(text: member.woredaEn),
      'benFirstName': TextEditingController(text: member.benFirstName),
      'benFatherName': TextEditingController(text: member.benFatherName),
      'benGrandFatherName': TextEditingController(text: member.benGrandFatherName),
      'benFaydaFan': TextEditingController(text: member.benFaydaFan),
      'benDob': TextEditingController(text: member.benDob),
      'benAge': TextEditingController(text: member.benAge.toString()),
      'benGender': TextEditingController(text: member.benGender),
      'benPhone': TextEditingController(text: member.benPhone),
      'benRelationship': TextEditingController(text: member.benRelationship),
    };

    Widget field(String key, String label, {TextInputType? keyboard}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: fields[key],
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: label, isDense: true),
      ),
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.cardNavy,
        title: Text(
          isAm ? 'የአባል መረጃ ማስተካከያ' : 'Edit Member Information',
          style: const TextStyle(color: AppTheme.gold),
        ),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${isAm ? 'የአባል ቁጥር' : 'Member ID'}: ${member.id}',
                    style: const TextStyle(color: AppTheme.textMuted)),
                const SizedBox(height: 12),
                Text(isAm ? 'የአባሉ መረጃ' : 'Member details',
                    style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                field('firstName', isAm ? 'ስም' : 'First name'),
                field('fatherName', isAm ? 'የአባት ስም' : 'Father name'),
                field('grandFatherName', isAm ? 'የአያት ስም' : 'Grandfather name'),
                field('faydaFan', 'FAN'),
                field('phone', isAm ? 'ስልክ ቁጥር' : 'Phone number', keyboard: TextInputType.phone),
                field('dob', isAm ? 'የትውልድ ቀን' : 'Date of birth'),
                field('age', isAm ? 'እድሜ' : 'Age', keyboard: TextInputType.number),
                field('gender', isAm ? 'ጾታ' : 'Gender'),
                field('address', isAm ? 'አድራሻ' : 'Address'),
                field('occupation', isAm ? 'የሥራ ዘርፍ' : 'Occupation'),
                const Divider(),
                Text(isAm ? 'የሁለት ቋንቋ መረጃ' : 'Bilingual identity details',
                    style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                field('firstNameAm', 'ስም (አማርኛ)'),
                field('fatherNameAm', 'የአባት ስም (አማርኛ)'),
                field('grandFatherNameAm', 'የአያት ስም (አማርኛ)'),
                field('firstNameEn', 'First name (English)'),
                field('fatherNameEn', 'Father name (English)'),
                field('grandFatherNameEn', 'Grandfather name (English)'),
                field('dobGregorian', 'Date of birth (Gregorian)'),
                field('dobEthiopian', 'የትውልድ ቀን (Ethiopian)'),
                field('cityAm', 'ከተማ (አማርኛ)'),
                field('cityEn', 'City (English)'),
                field('subCityAm', 'ክፍለ ከተማ (አማርኛ)'),
                field('subCityEn', 'Sub-city (English)'),
                field('woredaAm', 'ወረዳ (አማርኛ)'),
                field('woredaEn', 'Woreda (English)'),
                Text(isAm ? 'የወራሽ መረጃ' : 'Beneficiary details',
                    style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                field('benFirstName', isAm ? 'የወራሽ ስም' : 'Beneficiary first name'),
                field('benFatherName', isAm ? 'የወራሽ አባት ስም' : 'Beneficiary father name'),
                field('benGrandFatherName', isAm ? 'የወራሽ አያት ስም' : 'Beneficiary grandfather name'),
                field('benFaydaFan', 'Beneficiary FAN'),
                field('benDob', isAm ? 'የወራሽ የትውልድ ቀን' : 'Beneficiary date of birth'),
                field('benAge', isAm ? 'የወራሽ እድሜ' : 'Beneficiary age', keyboard: TextInputType.number),
                field('benGender', isAm ? 'የወራሽ ጾታ' : 'Beneficiary gender'),
                field('benPhone', isAm ? 'የወራሽ ስልክ' : 'Beneficiary phone', keyboard: TextInputType.phone),
                field('benRelationship', isAm ? 'ዝምድና' : 'Relationship'),
                const SizedBox(height: 8),
                Text(isAm
                    ? 'ማስታወሻ፦ ለውጡ በAudit Log ይመዘገባል።'
                    : 'Note: This change will be recorded in the audit log.',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(isAm ? 'ሰርዝ' : 'Cancel'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.save_rounded, size: 18),
            label: Text(isAm ? 'አስቀምጥ' : 'Save changes'),
            onPressed: () {
              final age = int.tryParse(fields['age']!.text.trim());
              final benAge = int.tryParse(fields['benAge']!.text.trim());
              if ([ 'firstName', 'fatherName', 'grandFatherName', 'faydaFan', 'phone', 'dob', 'gender', 'address', 'occupation', 'benFirstName', 'benFatherName', 'benGrandFatherName', 'benFaydaFan', 'benDob', 'benGender', 'benPhone', 'benRelationship' ].any((key) => fields[key]!.text.trim().isEmpty) || age == null || benAge == null || age < 0 || benAge < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isAm ? 'እባክዎ ሁሉንም መረጃ በትክክል ይሙሉ' : 'Please complete all fields correctly')),
                );
                return;
              }
              final updated = MemberModel(
                id: member.id,
                firstName: fields['firstName']!.text.trim(),
                fatherName: fields['fatherName']!.text.trim(),
                grandFatherName: fields['grandFatherName']!.text.trim(),
                faydaFan: fields['faydaFan']!.text.trim(),
                phone: fields['phone']!.text.trim(),
                dob: fields['dob']!.text.trim(),
                age: age,
                gender: fields['gender']!.text.trim(),
                nationality: member.nationality,
                address: fields['address']!.text.trim(),
                occupation: fields['occupation']!.text.trim(),
                firstNameAm: fields['firstNameAm']!.text.trim(),
                fatherNameAm: fields['fatherNameAm']!.text.trim(),
                grandFatherNameAm: fields['grandFatherNameAm']!.text.trim(),
                firstNameEn: fields['firstNameEn']!.text.trim(),
                fatherNameEn: fields['fatherNameEn']!.text.trim(),
                grandFatherNameEn: fields['grandFatherNameEn']!.text.trim(),
                dobGregorian: fields['dobGregorian']!.text.trim(),
                dobEthiopian: fields['dobEthiopian']!.text.trim(),
                cityAm: fields['cityAm']!.text.trim(),
                cityEn: fields['cityEn']!.text.trim(),
                subCityAm: fields['subCityAm']!.text.trim(),
                subCityEn: fields['subCityEn']!.text.trim(),
                woredaAm: fields['woredaAm']!.text.trim(),
                woredaEn: fields['woredaEn']!.text.trim(),
                pin: member.pin,
                isAdmin: member.isAdmin,
                isSuperAdmin: member.isSuperAdmin,
                isApproved: member.isApproved,
                photoPath: member.photoPath,
                benFirstName: fields['benFirstName']!.text.trim(),
                benFatherName: fields['benFatherName']!.text.trim(),
                benGrandFatherName: fields['benGrandFatherName']!.text.trim(),
                benFaydaFan: fields['benFaydaFan']!.text.trim(),
                benDob: fields['benDob']!.text.trim(),
                benAge: benAge,
                benGender: fields['benGender']!.text.trim(),
                benPhone: fields['benPhone']!.text.trim(),
                benRelationship: fields['benRelationship']!.text.trim(),
              );
              final saved = provider.updateMemberAsSuperAdmin(updated);
              if (!saved) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isAm ? 'የSuper Admin ፈቃድ ያስፈልጋል' : 'Super Admin permission required')),
                );
                return;
              }
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(isAm ? 'የአባሉ መረጃ ተስተካክሏል' : 'Member information updated')),
              );
            },
          ),
        ],
      ),
    ).then((_) { for (final c in fields.values) { c.dispose(); } });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAm = provider.isAmharic;
    final fmt = NumberFormat('#,##0.00', 'en_US');

    final pendingMembers = provider.members.where((m) => !m.isApproved).toList();
    final pendingPayments = provider.paymentRequests.where((p) => !p.isApproved).toList();
    final pendingLoans = provider.loanRequests.where((l) => !l.isApproved).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navAdmin),
        actions: [
          IconButton(
            tooltip: isAm ? 'Excel ሪፖርት አውርድ' : 'Export Excel Report',
            icon: const Icon(Icons.table_view_rounded, color: AppTheme.gold),
            onPressed: () async {
              final path = await ExportService.exportSaccoReportExcel(
                members: provider.members,
                expenses: provider.expenses,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isAm ? 'የ Excel ሪፖርት ተቀምጧል: $path' : 'Excel saved: $path',
                    ),
                    backgroundColor: AppTheme.success,
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Overall SACCO Stats Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.7,
            children: [
              _StatCard(
                isAm ? 'ጠቅላላ አባላት' : 'Total Members',
                '${provider.members.length}',
                AppTheme.gold,
              ),
              _StatCard(
                isAm ? 'ጠቅላላ ቁጠባ' : 'Total Savings',
                '${fmt.format(provider.totalSaccoSavings)} ETB',
                AppTheme.success,
              ),
              _StatCard(
                isAm ? 'ጠቅላላ ሼር ዋጋ' : 'Total Shares',
                '${fmt.format(provider.totalSaccoSharesValue)} ETB',
                AppTheme.gold,
              ),
              _StatCard(
                isAm ? 'ንቁ ብድሮች' : 'Active Loans',
                '${fmt.format(provider.totalActiveLoans)} ETB',
                AppTheme.danger,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Export Excel & Add Expense Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final path = await ExportService.exportSaccoReportExcel(
                      members: provider.members,
                      expenses: provider.expenses,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isAm ? 'Excel ተዘጋጅቷል: $path' : 'Excel exported: $path'),
                          backgroundColor: AppTheme.success,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(isAm ? 'Excel ሪፖርት' : 'Export Excel', style: const TextStyle(fontSize: 13)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.gold,
                    side: const BorderSide(color: AppTheme.gold),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => _showAddExpenseDialog(context),
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: Text(isAm ? 'ወጪ መዝግብ' : 'Add Expense', style: const TextStyle(fontSize: 13)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Super Admin member management
          if (provider.currentUser?.isSuperAdmin == true) ...[
            Text(
              isAm ? 'የአባላት መረጃ አስተዳደር' : 'Member Information Management',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold),
            ),
            const SizedBox(height: 8),
            ...provider.members.map((m) => Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline_rounded)),
                title: Text(m.fullName),
                subtitle: Text('${m.id}  •  ${m.phone}  •  FAN: ${m.faydaFan}'),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: isAm ? 'መረጃ አስተካክል' : 'Edit member',
                  icon: const Icon(Icons.edit_rounded, color: AppTheme.gold),
                  onPressed: () => _showEditMemberDialog(context, m),
                ),
              ),
            )),
            if (provider.memberChangeLogs.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(isAm ? 'የመረጃ ለውጥ ታሪክ' : 'Recent member changes',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.gold)),
              ...provider.memberChangeLogs.take(10).map((log) => ListTile(
                dense: true,
                leading: const Icon(Icons.history_rounded, color: AppTheme.textMuted),
                title: Text('${log['memberNameAfter']} (${log['memberId']})'),
                subtitle: Text('${log['adminName']} • ${log['changedAt']}'),
              )),
            ],
            const SizedBox(height: 18),
          ],

          // 1. Pending Members
          Text(
            '${isAm ? 'ማጽደቅ የሚጠብቁ አዲስ አባላት' : 'Pending Member Approvals'} (${pendingMembers.length})',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold),
          ),
          const SizedBox(height: 8),
          if (pendingMembers.isEmpty)
            Text(isAm ? 'ምንም የለም' : 'None pending', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12))
          else
            ...pendingMembers.map(
              (m) => Card(
                child: ListTile(
                  title: Text('${m.fullName} (${m.id})'),
                  subtitle: Text('+251${m.phone} | FAN: ${m.faydaFan}'),
                  trailing: ElevatedButton(
                    onPressed: () => provider.approveMember(m.id),
                    child: Text(isAm ? 'አጽድቅ' : 'Approve'),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),

          // 2. Pending Payments
          Text(
            '${isAm ? 'ማጽደቅ የሚጠብቁ ክፍያዎች' : 'Pending Payment Approvals'} (${pendingPayments.length})',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold),
          ),
          const SizedBox(height: 8),
          if (pendingPayments.isEmpty)
            Text(isAm ? 'ምንም የለም' : 'None pending', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12))
          else
            ...pendingPayments.map(
              (p) => Card(
                child: ListTile(
                  title: Text('${p.memberName} (${p.type.toUpperCase()})'),
                  subtitle: Text('${fmt.format(p.amount)} ETB | Ref: ${p.receiptNo}'),
                  trailing: ElevatedButton(
                    onPressed: () => provider.approvePayment(p.id),
                    child: Text(isAm ? 'አጽድቅ' : 'Approve'),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),

          // 3. Pending Loans
          Text(
            '${isAm ? 'ማጽደቅ የሚጠብቁ ብድሮች' : 'Pending Loan Approvals'} (${pendingLoans.length})',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold),
          ),
          const SizedBox(height: 8),
          if (pendingLoans.isEmpty)
            Text(isAm ? 'ምንም የለም' : 'None pending', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12))
          else
            ...pendingLoans.map(
              (l) => Card(
                child: ListTile(
                  title: Text('${l.memberName} - ${fmt.format(l.amount)} ETB'),
                  subtitle: Text('${l.loanType} | ${l.months} ${isAm ? 'ወራት' : 'mos'}'),
                  trailing: ElevatedButton(
                    onPressed: () => provider.approveLoan(l.id),
                    child: Text(isAm ? 'አጽድቅ' : 'Approve'),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),

          // 4. Policy Documents Upload
          Text(
            isAm ? 'የማኅበሩ ደንቦች መጫኛ' : 'Upload Policy Documents',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold),
          ),
          const SizedBox(height: 8),
          ...provider.policyDocs.map(
            (doc) => Card(
              child: ListTile(
                title: Text(isAm ? doc.titleAm : doc.titleEn, style: const TextStyle(fontSize: 13)),
                subtitle: Text(doc.fileName ?? (isAm ? 'ፋይል አልተመረጠም' : 'No file selected'), style: const TextStyle(fontSize: 11)),
                trailing: IconButton(
                  icon: const Icon(Icons.upload_file, color: AppTheme.gold),
                  onPressed: () async {
                    final result = await FilePicker.platform.pickFiles();
                    if (result != null && result.files.single.path != null) {
                      provider.updatePolicyDoc(
                        doc.key,
                        result.files.single.path!,
                        result.files.single.name,
                      );
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
