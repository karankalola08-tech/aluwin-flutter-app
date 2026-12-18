import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/attendance_item.dart';

class ReportExportService {
  static Future<void> exportAttendanceToPdf(List<AttendanceItem> list) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            cross: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Aluwin Solution - Attendance Report',
                style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 15),
              pw.Table.fromTextArray(
                headers: ['User', 'Date', 'In Time', 'In Location', 'Out Time', 'Out Location'],
                data: list.map((item) => [
                  item.username,
                  item.date,
                  item.checkInTime,
                  item.checkInLocation,
                  item.checkOutTime,
                  item.checkOutLocation,
                ]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                cellAlignment: pw.Alignment.centerLeft,
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static Future<void> exportAttendanceToExcel(List<AttendanceItem> list) async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Attendance Report'];
    excel.delete('Sheet1');

    sheetObject.appendRow([
      TextCellValue('Username'),
      TextCellValue('Date'),
      TextCellValue('Check-In Time'),
      TextCellValue('Check-In Location'),
      TextCellValue('Check-Out Time'),
      TextCellValue('Check-Out Location'),
    ]);

    for (var item in list) {
      sheetObject.appendRow([
        TextCellValue(item.username),
        TextCellValue(item.date),
        TextCellValue(item.checkInTime),
        TextCellValue(item.checkInLocation),
        TextCellValue(item.checkOutTime),
        TextCellValue(item.checkOutLocation),
      ]);
    }

    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/Attendance_Report_${DateTime.now().millisecondsSinceEpoch}.xlsx');
    final bytes = excel.save();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)], text: 'Aluwin Solution Attendance Report Excel');
    }
  }
}
