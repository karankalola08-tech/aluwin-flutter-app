import 'package:flutter/material.dart';
import '../models/alu_report_item.dart';
import '../services/database_helper.dart';
import '../services/session_manager.dart';
import '../services/pdf_excel_service.dart';

class MaterialReportScreen extends StatefulWidget {
  const MaterialReportScreen({super.key});

  @override
  State<MaterialReportScreen> createState() => _MaterialReportScreenState();
}

class _MaterialReportScreenState extends State<MaterialReportScreen> {
  bool _isHardwareTab = false;
  List<AluReportItem> _aluItems = [];
  bool _isLoading = true;
  double _aluRate = 0.0;

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  Future<void> _loadReportData() async {
    final rateStr = await SessionManager.getAluRate();
    _aluRate = double.tryParse(rateStr) ?? 0.0;

    final items = await DatabaseHelper.instance.getAluReportItemsBySeries('All Aluminum Sections');
    setState(() {
      _aluItems = items;
      _isLoading = false;
    });
  }

  void _showAluExportOptionsDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return SimpleDialog(
          title: const Text('Select Option', style: TextStyle(color: Color(0xFF11369E), fontWeight: FontWeight.bold)),
          children: [
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(ctx);
                PdfExcelService.exportAluReportPdf(
                  title: 'All Aluminum Sections',
                  items: _aluItems,
                  aluRate: _aluRate,
                  shouldPrint: true,
                  shouldShare: false,
                );
              },
              child: const Text('𖠁 Print Report'),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(ctx);
                PdfExcelService.exportAluReportPdf(
                  title: 'All Aluminum Sections',
                  items: _aluItems,
                  aluRate: _aluRate,
                  shouldPrint: false,
                  shouldShare: true,
                );
              },
              child: const Text('📤 Share PDF (WhatsApp / Apps)'),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(ctx);
                PdfExcelService.exportAluReportCsv(
                  title: 'All Aluminum Sections',
                  items: _aluItems,
                  aluRate: _aluRate,
                  shouldShare: true,
                );
              },
              child: const Text('📊 Share Excel (.csv)'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double totalKgsSum = 0.0;
    double totalAmtSum = 0.0;
    for (var item in _aluItems) {
      final kgs = item.totalQtyInKgs;
      totalKgsSum += kgs;
      totalAmtSum += kgs * _aluRate;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFEFF1FF),
      appBar: AppBar(
        title: const Text('Material Report', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF11369E),
        actions: [
          IconButton(
            icon: const Icon(Icons.print, color: Colors.white),
            onPressed: _showAluExportOptionsDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isHardwareTab ? const Color(0xFF11369E) : Colors.white,
                      foregroundColor: _isHardwareTab ? Colors.white : const Color(0xFF11369E),
                    ),
                    onPressed: () => setState(() => _isHardwareTab = true),
                    child: const Text('Hardware Report'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !_isHardwareTab ? const Color(0xFF11369E) : Colors.white,
                      foregroundColor: !_isHardwareTab ? Colors.white : const Color(0xFF11369E),
                    ),
                    onPressed: () => setState(() => _isHardwareTab = false),
                    child: const Text('Aluminum Report'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _isHardwareTab
                    ? const Center(child: Text('Hardware Material Report'))
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(12),
                          child: DataTable(
                            headingRowColor: MaterialStateProperty.all(const Color(0xFF11369E)),
                            columns: const [
                              DataColumn(label: Text('Series', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Section Code', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Section Name', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Size Value', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Qty (Pcs)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Weight (kg/m)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Total Qty (in Kgs)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Total Amount (₹)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                            ],
                            rows: _aluItems.map((item) {
                              final kgs = item.totalQtyInKgs;
                              final amt = kgs * _aluRate;
                              return DataRow(
                                cells: [
                                  DataCell(Text(item.seriesName)),
                                  DataCell(Text(item.sectionCode, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF11369E)))),
                                  DataCell(Text(item.sectionName)),
                                  DataCell(Text(item.sizeValue > 0 ? item.sizeValue.toStringAsFixed(1) : '-')),
                                  DataCell(Text(item.qty.toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
                                  DataCell(Text(item.weight.toStringAsFixed(2))),
                                  DataCell(Text('${kgs.toStringAsFixed(2)} Kg', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red))),
                                  DataCell(Text('₹ ${amt.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            color: const Color(0xFF11369E),
            width: double.infinity,
            child: Text(
              'Records: ${_aluItems.length}  |  Total Wgt: ${totalKgsSum.toStringAsFixed(2)} Kgs  |  Total Amount: ₹ ${totalAmtSum.toStringAsFixed(2)}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
