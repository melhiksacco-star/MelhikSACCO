import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/export_service.dart';
import '../services/sacco_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
            tooltip: isAm ? 'መረጃዬን በPDF አውርድ' : 'Download Profile PDF',
            onPressed: () => ExportService.exportMemberStatementPdf(user, provider.paymentRequests),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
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
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F6B4B),
                foregroundColor: const Color(0xFFE5B822),
                side: const BorderSide(color: Color(0xFFE5B822)),
              ),
              onPressed: () => ExportService.exportMemberStatementPdf(user, provider.paymentRequests),
              icon: const Icon(Icons.download),
              label: Text(
                isAm ? 'የአባል መረጃ እና የቁጠባ መግለጫ (PDF) አውርድ' : 'Download Member & Savings Statement (PDF)',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
              ),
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
                _infoRow(isAm ? 'መለያ ቁጥር (ID):' : 'Member ID:', user.id),
                _infoRow(isAm ? 'ካርድ ቁጥር (FAN):' : 'Fayda FAN:', user.faydaFan),
                _infoRow(isAm ? 'ሙሉ ስም (አማርኛ):' : 'Full Name (AM):', user.fullNameAm),
                _infoRow('Full Name (English):', user.fullNameEn),
                _infoRow(isAm ? 'የትውልድ ቀን (EC / GC):' : 'DOB (EC / GC):', '${user.dobEthiopian} | ${user.dobGregorian}'),
                _infoRow(isAm ? 'ዕድሜ (Age):' : 'Age:', '${user.age}'),
                _infoRow(isAm ? 'ጾታ (Sex):' : 'Sex:', '${user.genderAm} | ${user.genderEn}'),
                _infoRow(isAm ? 'ስልክ ቁጥር (Phone):' : 'Phone:', user.phone),
                _infoRow(isAm ? 'ከተማ (City):' : 'City:', '${user.cityAm} | ${user.cityEn}'),
                _infoRow(isAm ? 'ክፍለ ከተማ (Sub-City):' : 'Sub-City:', '${user.subCityAm} | ${user.subCityEn}'),
                _infoRow(isAm ? 'ወረዳ (Woreda):' : 'Woreda:', '${user.woredaAm} | ${user.woredaEn}'),
                _infoRow(isAm ? 'የሥራ ዘርፍ (Occupation):' : 'Occupation:', user.occupation),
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
                _infoRow(isAm ? 'የትውልድ ቀን (EC / GC):' : 'DOB (EC / GC):', '${user.benDobEthiopian} | ${user.benDobGregorian}'),
                _infoRow(isAm ? 'ዕድሜ / ጾታ:' : 'Age / Sex:', '${user.benAge} | ${user.benGenderAm} (${user.benGenderEn})'),
                _infoRow(isAm ? 'ስልክ ቁጥር:' : 'Phone:', user.benPhone),
                _infoRow(isAm ? 'አድራሻ:' : 'Address:', '${user.benCityAm}፣ ${user.benSubCityAm}፣ ወረዳ ${user.benWoredaAm}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
