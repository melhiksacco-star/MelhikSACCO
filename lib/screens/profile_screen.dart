import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/sacco_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 4, child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey))),
          Expanded(
            flex: 6,
            child: Text(value.isNotEmpty ? value : '-', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SaccoProvider>().currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('መረጃ አልተገኘም')));

    return Scaffold(
      appBar: AppBar(title: const Text('የአባል መገለጫ (Fayda Profile)')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Center(
            child: CircleAvatar(
              radius: 45,
              backgroundColor: Colors.teal.shade100,
              backgroundImage: user.photoPath != null && user.photoPath!.isNotEmpty ? FileImage(File(user.photoPath!)) : null,
              child: user.photoPath == null || user.photoPath!.isEmpty ? const Icon(Icons.person, size: 45, color: Colors.teal) : null,
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('የአባል መረጃ (ከፋይዳ ካርድ - Locked)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
                  const Divider(),
                  _infoRow('መለያ ቁጥር (ID):', user.id),
                  _infoRow('ሙሉ ስም (አማርኛ):', user.fullNameAm),
                  _infoRow('Full Name (English):', user.fullNameEn),
                  _infoRow('ካርድ ቁጥር (FAN):', user.faydaFan),
                  _infoRow('የትውልድ ቀን (EC / GC):', '${user.dobEthiopian} | ${user.dobGregorian}'),
                  _infoRow('እድሜ (Age):', '${user.age} ዓመት'),
                  _infoRow('ጾታ (Sex):', '${user.genderAm} | ${user.genderEn}'),
                  _infoRow('ስልክ ቁጥር (Phone):', user.phone),
                  _infoRow('ከተማ (City):', '${user.cityAm} | ${user.cityEn}'),
                  _infoRow('ክፍለ ከተማ (Sub-City):', '${user.subCityAm} | ${user.subCityEn}'),
                  _infoRow('ወረዳ (Woreda):', '${user.woredaAm} | ${user.woredaEn}'),
                  _infoRow('የሥራ ዘርፍ (Occupation):', user.occupation),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('የወራሽ መረጃ (Beneficiary - Locked)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
                  const Divider(),
                  _infoRow('የወራሽ ስም (አማርኛ):', user.benFullNameAm),
                  _infoRow('Beneficiary Name (EN):', user.benFullNameEn),
                  _infoRow('የዝምድና አይነት:', user.benRelationship),
                  _infoRow('ካርድ ቁጥር (FAN):', user.benFaydaFan),
                  _infoRow('የትውልድ ቀን (EC / GC):', '${user.benDobEthiopian} | ${user.benDobGregorian}'),
                  _infoRow('እድሜ / ጾታ:', '${user.benAge} ዓመት | ${user.benGenderAm} (${user.benGenderEn})'),
                  _infoRow('ስልክ ቁጥር:', user.benPhone),
                  _infoRow('አድራሻ:', '${user.benCityAm}፣ ${user.benSubCityAm}፣ ወረዳ ${user.benWoredaAm}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
