import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sacco_models.dart';
import '../services/sacco_provider.dart';

class MemberHeaderBanner extends StatelessWidget {
  final MemberModel? member;
  const MemberHeaderBanner({super.key, this.member});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final activeMember = member ?? provider.currentUser;
    if (activeMember == null) return const SizedBox.shrink();

    final isAm = provider.isAmharic;
    final displayName = isAm
        ? (activeMember.fullNameAm.isNotEmpty ? activeMember.fullNameAm : activeMember.fullNameEn)
        : (activeMember.fullNameEn.isNotEmpty ? activeMember.fullNameEn : activeMember.fullNameAm);

    final displayGender = isAm
        ? (activeMember.genderAm.isNotEmpty ? activeMember.genderAm : activeMember.genderEn)
        : (activeMember.genderEn.isNotEmpty ? activeMember.genderEn : activeMember.genderAm);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F6B4B), Color(0xFF0A4732)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5B822).withValues(alpha: 0.6), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE5B822), width: 1.5),
            ),
            child: CircleAvatar(
              radius: 30,
              backgroundColor: const Color(0xFF161B22),
              backgroundImage: activeMember.photoPath != null && activeMember.photoPath!.isNotEmpty
                  ? FileImage(File(activeMember.photoPath!))
                  : null,
              child: activeMember.photoPath == null || activeMember.photoPath!.isEmpty
                  ? const Icon(Icons.person, size: 34, color: Color(0xFFE5B822))
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _badge('${isAm ? "መለያ" : "ID"}: ${activeMember.id}'),
                    if (displayGender.isNotEmpty)
                      _badge('${isAm ? "ጾታ" : "Sex"}: $displayGender'),
                    _badge('${isAm ? "ዕድሜ" : "Age"}: ${activeMember.age}'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE5B822).withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Color(0xFFE5B822), fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
