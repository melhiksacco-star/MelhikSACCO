import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/sacco_models.dart';
import '../utils/format_utils.dart';

class ExportService {
  static Future<File> exportMembersToCsv(List<MemberModel> members) async {
    final sb = StringBuffer();
    sb.writeln('SavingID,LoanID,FullNameAm,FullNameEn,Phone,FaydaFAN,Savings,Shares,LoanTaken,LoanPaid,RemainingLoan,Dividend');
    for (final m in members) {
      sb.writeln(
        '"${m.id}","${m.loanAccountId}","${m.fullNameAm}","${m.fullNameEn}","${m.phone}","${m.faydaFan}",'
        '${m.savings},${m.sharesCount},${m.loanTaken},${m.loanPaid},${m.remainingLoan},${m.dividend}',
      );
    }
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/melhik_members_${DateTime.now().millisecondsSinceEpoch}.csv');
    return await file.writeAsString(sb.toString());
  }

  static Future<Uint8List> buildMemberStatementBytes(MemberModel member, List<PaymentRequestModel> payments) async {
    final doc = pw.Document();
    final myPayments = payments.where((p) => p.memberId == member.id).toList();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context ctx) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#0F6B4B'),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('MELHIK SAVING & CREDIT COOPERATIVE', style: pw.TextStyle(color: PdfColors.white, fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    pw.Text('Member Official Profile & Financial Statement', style: pw.TextStyle(color: PdfColor.fromHex('#E5B822'), fontSize: 10)),
                  ],
                ),
                pw.Text(DateTime.now().toString().split(' ')[0], style: const pw.TextStyle(color: PdfColors.white, fontSize: 10)),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Text('1. Member Identification & Fayda Profile', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          pw.Divider(),
          pw.TableHelper.fromTextArray(
            headers: ['Field', 'Details'],
            data: [
              ['Saving Account ID', member.id],
              ['Loan Account ID', member.loanAccountId],
              ['Full Name (EN)', member.fullNameEn],
              ['Fayda Card Number (FAN)', member.faydaFan],
              ['Phone Number', '+251 ${member.phone}'],
              ['Date of Birth (EC / GC)', '${member.dobEthiopian} | ${member.dobGregorian}'],
              ['Gender / Age', '${member.genderEn} / ${member.age}'],
              ['Address', '${member.cityEn}, ${member.subCityEn}, Woreda ${member.woredaEn}'],
              ['Beneficiary Name', '${member.benFullNameEn} (${member.benRelationship})'],
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text('2. Account Financial Summary (Accounting Format)', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          pw.Divider(),
          pw.TableHelper.fromTextArray(
            headers: ['Account Category', 'Balance (ETB)'],
            data: [
              ['Total Savings', FormatUtils.money(member.savings)],
              ['Shares (${member.sharesCount} Shares)', FormatUtils.money(member.shareValue)],
              ['Dividend Earned', FormatUtils.money(member.dividend)],
              ['Max Regular Loan Capacity (3x)', FormatUtils.money(member.loanCapacity3x)],
              ['Max Asset/Business Loan Capacity (2x)', FormatUtils.money(member.loanCapacity2x)],
              ['Total Loan Taken', FormatUtils.money(member.loanTaken)],
              ['Total Loan Paid', FormatUtils.money(member.loanPaid)],
              ['Remaining Loan Balance', FormatUtils.money(member.remainingLoan)],
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text('3. Verified Payment Receipts History', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          pw.Divider(),
          if (myPayments.isEmpty)
            pw.Text('No payment receipts recorded yet.', style: const pw.TextStyle(fontSize: 10))
          else
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Type', 'Ref No', 'Gross', 'Fee', 'Net (ETB)', 'Status'],
              data: myPayments
                  .map((p) => [
                        p.paymentDate,
                        p.type,
                        p.receiptNo,
                        FormatUtils.money(p.amount),
                        FormatUtils.money(p.bankServiceCharge),
                        FormatUtils.money(p.netAmount),
                        p.isApproved ? 'Approved' : 'Pending',
                      ])
                  .toList(),
            ),
        ],
      ),
    );
    return doc.save();
  }

  static Future<void> openPdfPreviewAndDownload(
    BuildContext context, {
    required String title,
    required String fileName,
    required Future<Uint8List> Function() buildBytes,
  }) async {
    final bytes = await buildBytes();
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext ctx) => Scaffold(
          backgroundColor: const Color(0xFF0D1117),
          appBar: AppBar(
            backgroundColor: const Color(0xFF161B22),
            foregroundColor: const Color(0xFFE5B822),
            title: Text(title, style: const TextStyle(fontSize: 14)),
            actions: [
              TextButton.icon(
                onPressed: () async {
                  final dir = await getApplicationDocumentsDirectory();
                  final safeName = fileName.endsWith('.pdf') ? fileName : '$fileName.pdf';
                  final file = File('${dir.path}/$safeName');
                  await file.writeAsBytes(bytes);
                  await Printing.sharePdf(bytes: bytes, filename: safeName);
                },
                icon: const Icon(Icons.download, color: Color(0xFFE5B822), size: 18),
                label: const Text('Download PDF', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          body: PdfPreview(
            build: (_) async => bytes,
            pdfFileName: fileName.endsWith('.pdf') ? fileName : '$fileName.pdf',
            canChangeOrientation: false,
            canChangePageFormat: false,
            allowSharing: true,
            allowPrinting: true,
          ),
        ),
      ),
    );
  }

  static Future<void> exportMemberStatementPdf(
    BuildContext context,
    MemberModel member,
    List<PaymentRequestModel> payments,
  ) async {
    await openPdfPreviewAndDownload(
      context,
      title: 'Sample Preview - ${member.id}',
      fileName: 'Melhik_Statement_${member.id.replaceAll('/', '_')}.pdf',
      buildBytes: () => buildMemberStatementBytes(member, payments),
    );
  }
}
