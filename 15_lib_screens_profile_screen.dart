import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/member_header_banner.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAm = provider.isAmharic;
    final user = provider.currentUser!;

    return Scaffold(
      appBar: AppBar(title: Text(strings.navProfile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const MemberHeaderBanner(),
          Center(
            child: CircleAvatar(
              radius: 46,
              backgroundColor: AppTheme.cardNavyLight,
              backgroundImage: user.photoPath != null ? FileImage(File(user.photoPath!)) : null,
              child: user.photoPath == null
                  ? const Icon(Icons.person, size: 48, color: AppTheme.gold)
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          Text(
            '${user.id}  •  +251${user.phone}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.gold, fontSize: 13),
          ),
          const SizedBox(height: 20),

          // Member Personal Details
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAm ? 'የአባል የግል መረጃ' : 'Member Personal Details',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold),
                  ),
                  const Divider(height: 20),
                  _ProfileRow(strings.faydaFan, user.faydaFan),
                  _ProfileRow(strings.dob, '${user.dob} (${user.age})'),
                  _ProfileRow(strings.gender, user.gender),
                  _ProfileRow(strings.address, user.address),
                  _ProfileRow(strings.occupation, user.occupation),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Beneficiary Details
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAm ? 'የወራሽ መረጃ (Beneficiary)' : 'Beneficiary Information',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold),
                  ),
                  const Divider(height: 20),
                  _ProfileRow(isAm ? 'ሙሉ ስም' : 'Full Name', user.benFullName),
                  _ProfileRow(strings.faydaFan, user.benFaydaFan),
                  _ProfileRow(strings.phone9Digits, '+251${user.benPhone}'),
                  _ProfileRow(strings.relationship, user.benRelationship),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.danger,
              side: const BorderSide(color: AppTheme.danger),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () {
              provider.logout();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            icon: const Icon(Icons.logout_rounded),
            label: Text(isAm ? 'ውጣ (Sign Out)' : 'Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
