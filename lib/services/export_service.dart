import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/sacco_models.dart';

class ExportService {
  static Future<void> exportMembersToCsv(List<MemberModel> members) async {
    final buffer = StringBuffer();
    buffer.writeln(
      'ID,Full Name (AM),Full Name (EN),DOB (EC),DOB (GC),Age,Sex (AM),Sex (EN),FAN,Phone,City (AM),Sub-City (AM),Woreda (AM),Occupation,Beneficiary (AM),Relationship,Beneficiary Phone,Savings,Shares,Loan Taken,Loan Paid,Remaining Loan',
    );

    for (final m in members) {
      buffer.writeln(
        '"${m.id}","${m.fullNameAm}","${m.fullNameEn}","${m.dobEthiopian}","${m.dobGregorian}",${m.age},"${m.genderAm}","${m.genderEn}","${m.faydaFan}","${m.phone}","${m.cityAm}","${m.subCityAm}","${m.woredaAm}","${m.occupation}","${m.benFullNameAm}","${m.benRelationship}","${m.benPhone}",${m.savings},${m.sharesCount},${m.loanTaken},${m.loanPaid},${m.remainingLoan}',
      );
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/Melhik_SACCO_Members_19Code.csv');
    await file.writeAsString(buffer.toString());
    await Share.shareXFiles([XFile(file.path)], text: 'Melhik SACCO Members Report');
  }

  static Future<void> exportMemberStatementPdf(MemberModel m, List<PaymentRequestModel> payments) async {
    final pdf = pw.Document();
    final myPayments = payments.where((p) => p.memberId == m.id).toList();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('MELHIK SACCO - MEMBER STATEMENT', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
              pw.Text('Member ID: ${m.id}'),
              pw.Text('Name (EN): ${m.fullNameEn}'),
              pw.Text('Fayda FAN: ${m.faydaFan}'),
              pw.Text('DOB (EC / GC): ${m.dobEthiopian} / ${m.dobGregorian} (Age: ${m.age})'),
              pw.Text('Sex: ${m.genderEn} | Phone: ${m.phone}'),
              pw.Text('Address: ${m.cityEn}, ${m.subCityEn}, Woreda ${m.woredaEn}'),
              pw.Text('Occupation: ${m.occupation}'),
              pw.SizedBox(height: 8),
              pw.Text('Beneficiary: ${m.benFullNameEn} (${m.benRelationship}) - ${m.benPhone}'),
              pw.Divider(),
              pw.Text('Total Savings: ${m.savings.toStringAsFixed(2)} ETB'),
              pw.Text('Shares Count: ${m.sharesCount} (${m.shareValue.toStringAsFixed(2)} ETB)'),
              pw.Text('Remaining Loan: ${m.remainingLoan.toStringAsFixed(2)} ETB'),
              pw.SizedBox(height: 12),
              pw.Text('Payment History:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              ...myPayments.map(
                (p) => pw.Text(
                  '${p.paymentDate} | Ref: ${p.receiptNo} | Gross: ${p.amount.toStringAsFixed(2)} | Fee: ${p.bankServiceCharge.toStringAsFixed(2)} | Net: ${p.netAmount.toStringAsFixed(2)} ETB (${p.isApproved ? "Approved" : "Pending"})',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
            ],
          );
        },
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/Statement_${m.id}.pdf');
    await file.writeAsBytes(await pdf.save());
    await Share.shareXFiles([XFile(file.path)], text: 'Member Statement - ${m.id}');
  }
}
