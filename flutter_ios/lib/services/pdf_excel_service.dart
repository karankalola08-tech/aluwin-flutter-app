import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/alu_report_item.dart';

class PdfExcelService {
  // Generate & Print/Share Aluminum Report PDF
  static Future<void> exportAluReportPdf({
    required String title,
    required List<AluReportItem> items,
    required double aluRate,
    required bool shouldPrint,
    required bool shouldShare,
  }) async {
    final pdf = pw.Document();
    final currentDate = DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now());

    int totalQtySum = 0;
    double totalKgsSum = 0.0;
    double grandTotalAmountSum = 0.0;

    for (var item in items) {
      totalQtySum += item.qty;
      final kgs = item.totalQtyInKgs;
      totalKgsSum += kgs;
      grandTotalAmountSum += kgs * aluRate;
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        header: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text('ALUWIN SOLUTION', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.SizedBox(height: 4),
              pw.Text('$title - Aluminum Material Report', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800)),
              pw.SizedBox(height: 4),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text('Generated: $currentDate', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
              ),
              pw.Divider(thickness: 1, color: PdfColors.grey400),
              pw.SizedBox(height: 8),
            ],
          );
        },
        build: (pw.Context context) {
          final tableData = <List<String>>[];
          tableData.add(['Series', 'Section Code & Name', 'Size', 'Qty', 'Wgt (kg/m)', 'Tot (Kgs)', 'Perim', 'Coated', 'Total Amt (₹)']);

          for (var item in items) {
            final kgs = item.totalQtyInKgs;
            final amt = kgs * aluRate;
            final formattedSize = item.sizeValue > 0
                ? (item.sizeValue % 1 == 0 ? item.sizeValue.toStringAsFixed(0) : item.sizeValue.toStringAsFixed(2))
                : '-';

            final secDisp = '${item.sectionCode.isNotEmpty ? "${item.sectionCode} " : ""}${item.sectionName}';

            tableData.add([
              item.seriesName,
              secDisp,
              formattedSize,
              item.qty.toString(),
              item.weight.toStringAsFixed(2),
              kgs.toStringAsFixed(2),
              item.totalPerimeter.toStringAsFixed(1),
              item.coatedPerimeter.toStringAsFixed(1),
              amt.toStringAsFixed(2),
            ]);
          }

          return [
            pw.Table.fromTextArray(
              headers: tableData.first,
              data: tableData.sublist(1),
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              cellAlignment: pw.Alignment.center,
              columnWidths: {
                0: const pw.FlexColumnWidth(1.2),
                1: const pw.FlexColumnWidth(2.0),
                2: const pw.FlexColumnWidth(0.8),
                3: const pw.FlexColumnWidth(0.8),
                4: const pw.FlexColumnWidth(1.0),
                5: const pw.FlexColumnWidth(1.1),
                6: const pw.FlexColumnWidth(0.9),
                7: const pw.FlexColumnWidth(0.9),
                8: const pw.FlexColumnWidth(1.3),
              },
            ),
            pw.SizedBox(height: 12),
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              decoration: const pw.BoxDecoration(color: PdfColors.blue900),
              child: pw.Center(
                child: pw.Text(
                  'Records: ${items.length} | Stock Qty: $totalQtySum pcs | Total Wgt: ${totalKgsSum.toStringAsFixed(2)} Kgs | Total Amt: ₹ ${grandTotalAmountSum.toStringAsFixed(2)}',
                  style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                ),
              ),
            ),
          ];
        },
      ),
    );

    final bytes = await pdf.save();

    if (shouldPrint) {
      await Printing.layoutPdf(onLayout: (format) async => bytes);
    } else {
      final outputDir = await getTemporaryDirectory();
      final file = File('${outputDir.path}/${title.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}_Aluminum_Report.pdf');
      await file.writeAsBytes(bytes);

      if (shouldShare) {
        await Share.shareXFiles([XFile(file.path)], text: '$title Aluminum Material Report PDF');
      }
    }
  }

  // Generate & Share/Export Aluminum Report CSV
  static Future<void> exportAluReportCsv({
    required String title,
    required List<AluReportItem> items,
    required double aluRate,
    required bool shouldShare,
  }) async {
    final csvData = <List<dynamic>>[];
    final currentDate = DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now());

    csvData.add(['ALUWIN SOLUTION - ALUMINUM MATERIAL REPORT']);
    csvData.add(['Series: $title']);
    csvData.add(['Generated Date: $currentDate']);
    csvData.add([]);

    csvData.add(['Series', 'Section Code', 'Section Name', 'Size Value', 'Qty (Pcs)', 'Weight (kg/m)', 'Total Qty (in Kgs)', 'Total Perimeter', 'Coated Perimeter', 'Alu Rate (INR)', 'Total Amount (INR)', 'DOI']);

    int totalQtySum = 0;
    double totalKgsSum = 0.0;
    double grandTotalAmountSum = 0.0;

    for (var item in items) {
      totalQtySum += item.qty;
      final kgs = item.totalQtyInKgs;
      totalKgsSum += kgs;
      final amt = kgs * aluRate;
      grandTotalAmountSum += amt;

      final formattedSize = item.sizeValue > 0
          ? (item.sizeValue % 1 == 0 ? item.sizeValue.toStringAsFixed(0) : item.sizeValue.toStringAsFixed(2))
          : '-';

      csvData.add([
        item.seriesName,
        item.sectionCode,
        item.sectionName,
        formattedSize,
        item.qty,
        item.weight.toStringAsFixed(2),
        kgs.toStringAsFixed(2),
        item.totalPerimeter.toStringAsFixed(1),
        item.coatedPerimeter.toStringAsFixed(1),
        aluRate.toStringAsFixed(2),
        amt.toStringAsFixed(2),
        item.doi,
      ]);
    }

    csvData.add([]);
    csvData.add(['Total Aluminum Records', items.length, '', '', 'Total Stock Qty (Pcs)', totalQtySum, 'Total Weight (Kgs)', totalKgsSum.toStringAsFixed(2), 'Final Total Amount', 'INR ${grandTotalAmountSum.toStringAsFixed(2)}']);

    final csvString = const ListToCsvConverter().convert(csvData);
    final outputDir = await getTemporaryDirectory();
    final file = File('${outputDir.path}/${title.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}_Aluminum_Report.csv');
    await file.writeAsString(csvString);

    if (shouldShare) {
      await Share.shareXFiles([XFile(file.path)], text: '$title Aluminum Material Report CSV');
    }
  }
}
