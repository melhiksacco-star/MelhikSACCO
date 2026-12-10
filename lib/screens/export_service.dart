import 'dart:io';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/sacco_models.dart';

class ExportService {
  static final _currencyFmt = NumberFormat('#,##0.00', 'en_US');

  static Future<void> generateMemberStatementPdf({
    required MemberModel member,
    required List<PaymentRequestModel> payments,
    required List<LoanRequestModel> loans,
  }) async {
    final pdf = pw.Document();
    final memberPayments = payments.where((p) => p.memberId == member.id).toList();
    final memberLoans = loans.where((l) => l.memberId == member.id).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#0F6D45'),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'MELHIK SACCO LTD.',
                      style: pw.TextStyle(
                        color: PdfColor.fromHex('#E5B84B'),
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'Member Financial Statement',
                      style: const pw.TextStyle(color: PdfColors.white, fontSize: 11),
                    ),
                  ],
                ),
                pw.Text(
                  'Date: ${DateFormat('dd/MMM/yyyy').format(DateTime.now())}',
                  style: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text('Member ID: ${member.id}   |   Name: ${member.fullName}'),
          pw.Text('Phone: +251${member.phone}   |   Gender: ${member.gender}   |   Age: ${member.age}'),
          pw.Text('Fayda FAN: ${member.faydaFan}   |   Address: ${member.address}'),
          pw.Divider(height: 20),

          pw.Text(
            'Account Summary (ETB)',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: ['Category', 'Amount / Value (ETB)'],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#132232')),
            data: [
              ['Regular Savings Balance', _currencyFmt.format(member.savings)],
              ['Estimated Annual Interest (5%)', _currencyFmt.format(member.savingsInterest5Percent)],
              ['Shares (${member.sharesCount} @ 1,000 ETB)', _currencyFmt.format(member.shareValue)],
              ['Loan Eligibility Capacity (3x)', _currencyFmt.format(member.loanCapacity3x)],
              ['Total Loan Taken (with Interest)', _currencyFmt.format(member.loanTaken)],
              ['Total Loan Repaid', _currencyFmt.format(member.loanPaid)],
              ['Remaining Loan Balance', _currencyFmt.format(member.remainingLoan)],
              ['Accrued Dividend', _currencyFmt.format(member.dividend)],
            ],
          ),
          pw.SizedBox(height: 20),

          pw.Text(
            'Payment & Deposit History',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (memberPayments.isEmpty)
            pw.Text('No payment records found.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Type', 'Receipt No', 'Amount (ETB)', 'Status'],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#0F6D45')),
              data: memberPayments
                  .map((p) => [
                        p.date,
                        p.type.toUpperCase(),
                        p.receiptNo,
                        _currencyFmt.format(p.amount),
                        p.isApproved ? 'Approved' : 'Pending',
                      ])
                  .toList(),
            ),
          pw.SizedBox(height: 20),

          pw.Text(
            'Loan Requests History',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (memberLoans.isEmpty)
            pw.Text('No loan applications found.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Loan Type', 'Principal', 'Months', 'Total Return', 'Status'],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#132232')),
              data: memberLoans
                  .map((l) => [
                        l.date,
                        l.loanType,
                        _currencyFmt.format(l.amount),
                        '${l.months}',
                        _currencyFmt.format(l.totalReturn),
                        l.isApproved ? 'Approved' : 'Pending',
                      ])
                  .toList(),
            ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Melhik_Statement_${member.id}.pdf',
    );
  }

  static Future<String> exportSaccoReportExcel({
    required List<MemberModel> members,
    required List<ExpenseModel> expenses,
  }) async {
    final excel = Excel.createExcel();
    final Sheet sheet = excel['Members_Report'];
    excel.delete('Sheet1');

    sheet.appendRow([
      TextCellValue('Member ID'),
      TextCellValue('Full Name'),
      TextCellValue('Gender'),
      TextCellValue('Age'),
      TextCellValue('Phone'),
      TextCellValue('Fayda FAN'),
      TextCellValue('Savings (ETB)'),
      TextCellValue('Shares Count'),
      TextCellValue('Share Value (ETB)'),
      TextCellValue('Loan Taken (ETB)'),
      TextCellValue('Loan Paid (ETB)'),
      TextCellValue('Remaining Loan (ETB)'),
      TextCellValue('Dividend (ETB)'),
      TextCellValue('Status'),
    ]);

    for (final m in members) {
      sheet.appendRow([
        TextCellValue(m.id),
        TextCellValue(m.fullName),
        TextCellValue(m.gender),
        IntCellValue(m.age),
        TextCellValue('+251${m.phone}'),
        TextCellValue(m.faydaFan),
        DoubleCellValue(m.savings),
        IntCellValue(m.sharesCount),
        DoubleCellValue(m.shareValue),
        DoubleCellValue(m.loanTaken),
        DoubleCellValue(m.loanPaid),
        DoubleCellValue(m.remainingLoan),
        DoubleCellValue(m.dividend),
        TextCellValue(m.isApproved ? 'Active' : 'Pending'),
      ]);
    }

    final Sheet expSheet = excel['Expenses_Report'];
    expSheet.appendRow([
      TextCellValue('Expense ID'),
      TextCellValue('Date'),
      TextCellValue('Reason'),
      TextCellValue('Amount (ETB)'),
      TextCellValue('Spent By'),
    ]);

    for (final e in expenses) {
      expSheet.appendRow([
        TextCellValue(e.id),
        TextCellValue(e.date),
        TextCellValue(e.reason),
        DoubleCellValue(e.amount),
        TextCellValue(e.spentBy),
      ]);
    }

    final dir = await getApplicationDocumentsDirectory();
    final filePath =
        '${dir.path}/Melhik_SACCO_Report_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.xlsx';
    final fileBytes = excel.save();
    if (fileBytes != null) {
      final file = File(filePath);
      await file.writeAsBytes(fileBytes, flush: true);
    }
    return filePath;
  }
}
