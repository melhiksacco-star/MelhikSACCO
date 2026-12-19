import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/export_service.dart';
import '../services/sacco_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;

  void _showChangePinDialog(BuildContext context, SaccoProvider provider, bool isAm) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: Text(isAm ? 'የይለፍ ቃል (PIN) መቀየሪያ' : 'Change Security PIN',
            style: const TextStyle(color: Color(0xFFE5B822), fontSize: 15, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(labelText: isAm ? 'የቀድሞ PIN (4 አሃዝ)' : 'Current PIN', border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: newCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(labelText: isAm ? 'አዲስ PIN (4 አሃዝ)' : 'New PIN', border: const OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(isAm ? 'ሰርዝ' : 'Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F6B4B), foregroundColor: Colors.white),
            onPressed: () async {
              final ok = await provider.changePin(oldCtrl.text, newCtrl.text);
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(ok
                      ? (isAm ? 'የይለፍ ቃልዎ (PIN) በተሳካ ሁኔታ ተቀይሯል!' : 'PIN updated successfully!')
                      : (isAm ? 'የቀድሞ PIN ትክክል አይደለም ወይም 4 አሃዝ አይደለም!' : 'Invalid current PIN!')),
                  backgroundColor: ok ? const Color(0xFF0F6B4B) : Colors.redAccent,
                ),
              );
            },
            child: Text(isAm ? 'ቀይር' : 'Update'),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 4, child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.white60))),
          Expanded(
            flex: 6,
            child: Text(
              value.isNotEmpty ? value : '-',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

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

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        foregroundColor: const Color(0xFFE5B822),
        title: Text(isAm ? 'የአባል መገለጫ (Profile)' : 'Member Profile'),
        actions: [
          TextButton.icon(
            onPressed: provider.toggleLanguage,
            icon: const Icon(Icons.language, color: Color(0xFFE5B822), size: 18),
            label: Text(isAm ? 'EN' : 'አማ', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: isAm ? 'Sample እይ እና PDF አውርድ' : 'Preview & Download PDF',
            onPressed: () => ExportService.exportMemberStatementPdf(context, user, provider.paymentRequests),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE5B822), width: 2),
                ),
                child: CircleAvatar(
                  radius: 45,
                  backgroundColor: const Color(0xFF161B22),
                  backgroundImage: user.photoPath != null && user.photoPath!.isNotEmpty ? FileImage(File(user.photoPath!)) : null,
                  child: user.photoPath == null || user.photoPath!.isEmpty
                      ? const Icon(Icons.person, size: 45, color: Color(0xFFE5B822))
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F6B4B),
                foregroundColor: const Color(0xFFE5B822),
                side: const BorderSide(color: Color(0xFFE5B822)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () => ExportService.exportMemberStatementPdf(context, user, provider.paymentRequests),
              icon: const Icon(Icons.visibility),
              label: Text(
                isAm ? 'Sample እይ እና የአባል መረጃ PDF አውርድ' : 'Preview & Download Profile PDF',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 14),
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
                    isAm ? 'የአባል መረጃ (ከፋይዳ ካርድ - Locked)' : 'Member Details (Fayda ID - Locked)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE5B822)),
                  ),
                  const Divider(color: Colors.white24),
                  _infoRow(isAm ? 'የቁጠባ መለያ:' : 'Saving ID:', user.id),
                  _infoRow(isAm ? 'የብድር መለያ:' : 'Loan ID:', user.loanAccountId),
                  _infoRow(isAm ? 'ካርድ ቁጥር (FAN):' : 'Fayda FAN:', user.faydaFan),
                  _infoRow(isAm ? 'ሙሉ ስም (አማርኛ):' : 'Full Name (AM):', user.fullNameAm),
                  _infoRow('Full Name (English):', user.fullNameEn),
                  _infoRow(isAm ? 'የትውልድ ቀን (EC / GC):' : 'DOB (EC / GC):', '${user.dobEthiopian} | ${user.dobGregorian}'),
                  _infoRow(isAm ? 'ዕድሜ / ጾታ:' : 'Age / Sex:', '${user.age} | ${user.genderAm} (${user.genderEn})'),
                  _infoRow(isAm ? 'ስልክ ቁጥር:' : 'Phone:', '+251 ${user.phone}'),
                  _infoRow(isAm ? 'አድራሻ:' : 'Address:', '${user.cityAm}፣ ${user.subCityAm}፣ ወረዳ ${user.woredaAm}'),
                  _infoRow(isAm ? 'የሥራ ዘርፍ:' : 'Occupation:', user.occupation),
                ],
              ),
            ),
            const SizedBox(height: 12),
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
                    isAm ? 'የወራሽ መረጃ (Beneficiary - Locked)' : 'Beneficiary Details (Locked)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE5B822)),
                  ),
                  const Divider(color: Colors.white24),
                  _infoRow(isAm ? 'የወራሽ ስም (አማርኛ):' : 'Beneficiary (AM):', user.benFullNameAm),
                  _infoRow('Beneficiary Name (EN):', user.benFullNameEn),
                  _infoRow(isAm ? 'የዝምድና አይነት:' : 'Relationship:', user.benRelationship),
                  _infoRow(isAm ? 'ካርድ ቁጥር (FAN):' : 'Fayda FAN:', user.benFaydaFan),
                  _infoRow(isAm ? 'ስልክ ቁጥር:' : 'Phone:', '+251 ${user.benPhone}'),
                  _infoRow(isAm ? 'አድራሻ:' : 'Address:', '${user.benCityAm}፣ ${user.benSubCityAm}፣ ወረዳ ${user.benWoredaAm}'),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Settings & Security Section
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF161B22),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF0F6B4B)),
              ),
              child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
isAm ? 'ቅንብሮች እና ደህንነት (Settings)' : 'Account Settings & Security',
style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE5B822), fontSize: 14),
),
const Divider(color: Colors.white24),
ListTile(
contentPadding: EdgeInsets.zero,
leading: const Icon(Icons.lock_reset, color: Color(0xFFE5B822)),
title: Text(isAm ? 'የይለፍ ቃል (PIN) ቀይር' : 'Change Security PIN', style: const TextStyle(color: Colors.white, fontSize: 13.5)),
subtitle: Text(isAm ? 'ባለ 4 አሃዝ የመግቢያ PIN ያሻሽሉ' : 'Update your 4-digit login PIN', style: const TextStyle(color: Colors.white54, fontSize: 11.5)),
trailing: const Icon(Icons.chevron_right, color: Colors.white54),
onTap: () => _showChangePinDialog(context, provider, isAm),
),
ListTile(
contentPadding: EdgeInsets.zero,
leading: const Icon(Icons.translate, color: Color(0xFF3FB950)),
title: Text(isAm ? 'የቋንቋ ምርጫ (Language)' : 'App Language', style: const TextStyle(color: Colors.white, fontSize: 13.5)),
subtitle: Text(isAm ? 'አሁን: አማርኛ (ለመቀየር ይንኩ)' : 'Current: English (Tap to switch)', style: const TextStyle(color: Colors.white54, fontSize: 11.5)),
trailing: Text(isAm ? 'English' : 'አማርኛ', style: const TextStyle(color: Color(0xFFE5B822), fontWeight: FontWeight.bold)),
onTap: provider.toggleLanguage,
),
SwitchListTile(
contentPadding: EdgeInsets.zero,
activeColor: const Color(0xFF3FB950),
secondary: const Icon(Icons.notifications_active, color: Colors.tealAccent),
title: Text(isAm ? 'የዋስትና እና ክፍያ ማሳወቂያዎች' : 'Guarantor & Payment Alerts', style: const TextStyle(color: Colors.white, fontSize: 13.5)),
value: _notificationsEnabled,
onChanged: (v) => setState(() => _notificationsEnabled = v),
),
const Divider(color: Colors.white24),
SizedBox(
width: double.infinity,
child: OutlinedButton.icon(
style: OutlinedButton.styleFrom(
foregroundColor: Colors.redAccent,
side: const BorderSide(color: Colors.redAccent),
padding: const EdgeInsets.symmetric(vertical: 12),
),
onPressed: () {
provider.logout();
Navigator.pushAndRemoveUntil(
context,
MaterialPageRoute(builder: (BuildContext ctx) => const LoginScreen()),
(route) => false,
);
},
icon: const Icon(Icons.logout),
label: Text(isAm ? 'ከአካውንት ውጣ (Sign Out)' : 'Sign Out', style: const TextStyle(fontWeight: FontWeight.bold)),
),
),
],
),
),
],
),
),
);
}
}


