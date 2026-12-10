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
    final activeMember = member ?? context.watch<SaccoProvider>().currentUser;
    if (activeMember == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00695C), Color(0xFF00897B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            backgroundImage: activeMember.photoPath != null && activeMember.photoPath!.isNotEmpty
                ? FileImage(File(activeMember.photoPath!))
                : null,
            child: activeMember.photoPath == null || activeMember.photoPath!.isEmpty
                ? const Icon(Icons.person, size: 34, color: Color(0xFF00695C))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activeMember.fullNameAm.isNotEmpty ? activeMember.fullNameAm : activeMember.fullNameEn,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                if (activeMember.fullNameEn.isNotEmpty)
                  Text(activeMember.fullNameEn, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(6)),
                      child: Text('ID: ${activeMember.id}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                    if (activeMember.faydaFan.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(6)),
                        child: Text('FAN: ${activeMember.faydaFan}', style: const TextStyle(color: Colors.white, fontSize: 11)),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
