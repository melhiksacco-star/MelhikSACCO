import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sacco_models.dart';
import '../services/export_service.dart';
import '../services/sacco_provider.dart';
import '../widgets/member_header_banner.dart';

class AboutSaccoScreen extends StatelessWidget {
  const AboutSaccoScreen({super.key});

  Future<void> _previewAndDownloadPolicy(BuildContext context, PolicyDocModel doc, bool isAm) async {
    if (doc.filePath == null || doc.filePath!.isEmpty || !File(doc.filePath!).existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isAm ? 'ይህ ሰነድ ገና በአስተዳዳሪ አልተጫነም።' : 'This document has not been uploaded by admin yet.'),
        ),
      );
      return;
    }
    await ExportService.openPdfPreviewAndDownload(
      context,
      title: isAm ? doc.titleAm : doc.titleEn,
      fileName: doc.fileName ?? '${doc.key}.pdf',
      buildBytes: () => File(doc.filePath!).readAsBytes(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final isAm = provider.isAmharic;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        foregroundColor: const Color(0xFFE5B822),
        title: Text(isAm ? 'ስለ መልሕቅ SACCO እና ደንቦች' : 'About Melhik SACCO & Bylaws'),
        actions: [
          TextButton.icon(
            onPressed: provider.toggleLanguage,
            icon: const Icon(Icons.language, color: Color(0xFFE5B822), size: 18),
            label: Text(isAm ? 'EN' : 'አማ', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const MemberHeaderBanner(),
            const SizedBox(height: 16),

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
                    isAm ? 'መልሕቅ ገንዘብ ቁጠባና ብድር ኃ/የተ/መ/ሥ/ማ' : 'Melhik Saving & Credit Cooperative Ltd.',
                    style: const TextStyle(color: Color(0xFFE5B822), fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isAm
                        ? 'መልሕቅ የገንዘብ ቁጠባና ብድር ኃላፊነቱ የተወሰነ መሠረታዊ ኅብረት ሥራ ማኅበር የአባላቱን የቁጠባ ባህል ለማሳደግ፣ ፍትሃዊና ፈጣን ብድር ለማቅረብ እንዲሁም አባላትን የትርፍ ተካፋይ ለማድረግ የተቋቋመ ዘመናዊ ማኅበር ነው።'
                        : 'Melhik Saving & Credit Cooperative is a modern member-owned cooperative established to promote saving culture, provide fair and fast loans, and share annual dividends.',
                    style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            Text(
              isAm ? 'የማኅበሩ መተዳደሪያ ደንቦችና መመሪያዎች (Sample እይ እና አውርድ)' : 'Society Bylaws & Policies (Preview & Download)',
              style: const TextStyle(color: Color(0xFFE5B822), fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            ...provider.policyDocs.map((doc) {
              final hasFile = doc.fileName != null && doc.fileName!.isNotEmpty;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF161B22),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: hasFile ? const Color(0xFF0F6B4B) : Colors.grey.shade800),
                ),
                child: ListTile(
                  onTap: () => _previewAndDownloadPolicy(context, doc, isAm),
                  leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent, size: 30),
                  title: Text(isAm ? doc.titleAm : doc.titleEn, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    hasFile
                        ? '${isAm ? "ፋይል" : "File"}: ${doc.fileName}'
                        : (isAm ? 'ገና አልተጫነም' : 'Not uploaded yet'),
                    style: TextStyle(color: hasFile ? const Color(0xFF3FB950) : Colors.white54, fontSize: 11.5),
                  ),
                  trailing: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hasFile ? const Color(0xFF0F6B4B) : Colors.grey.shade800,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    onPressed: () => _previewAndDownloadPolicy(context, doc, isAm),
                    icon: const Icon(Icons.visibility, size: 15, color: Color(0xFFE5B822)),
                    label: Text(isAm ? 'Sample እይ' : 'Preview', style: const TextStyle(fontSize: 11.5)),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
