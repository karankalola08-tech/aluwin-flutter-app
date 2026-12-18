import 'package:flutter/material.dart';
import '../models/attendance_item.dart';
import '../services/db_helper.dart';
import '../services/excel_pdf_service.dart';

class AttendanceReportScreen extends StatefulWidget {
  const AttendanceReportScreen({super.key});

  @override
  State<AttendanceReportScreen> createState() => _AttendanceReportScreenState();
}

class _AttendanceReportScreenState extends State<AttendanceReportScreen> {
  List<AttendanceItem> _list = [];
  bool _isLoading = true;
  String _userFilter = "";
  String _dateFilter = "";

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  void _loadReport() async {
    setState(() => _isLoading = true);
    final data = await DBHelper.instance.getAttendanceReport(
      usernameFilter: _userFilter,
      dateFilter: _dateFilter,
    );
    setState(() {
      _list = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181818),
      appBar: AppBar(
        title: const Text('Attendance Report'),
        backgroundColor: const Color(0xFF222222),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
            onPressed: _list.isEmpty ? null : () => ReportExportService.exportAttendanceToPdf(_list),
          ),
          IconButton(
            icon: const Icon(Icons.table_chart, color: Colors.greenAccent),
            onPressed: _list.isEmpty ? null : () => ReportExportService.exportAttendanceToExcel(_list),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : _list.isEmpty
              ? const Center(child: Text('No Attendance Records Found.', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _list.length,
                  itemBuilder: (context, index) {
                    final item = _list[index];
                    return Card(
                      color: const Color(0xFF262626),
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  item.username,
                                  style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Text(
                                  item.date,
                                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                                ),
                              ],
                            ),
                            const Divider(color: Colors.white24, height: 20),
                            Row(
                              children: [
                                const Icon(Icons.login, color: Colors.green, size: 18),
                                const SizedBox(width: 8),
                                Text("Check-In: ${item.checkInTime}", style: const TextStyle(color: Colors.white)),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 26, top: 4),
                              child: Text(item.checkInLocation, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(Icons.logout, color: Colors.redAccent, size: 18),
                                const SizedBox(width: 8),
                                Text("Check-Out: ${item.checkOutTime}", style: const TextStyle(color: Colors.white)),
                              ],
                            ),
                            if (item.checkOutLocation != '-')
                              Padding(
                                padding: const EdgeInsets.only(left: 26, top: 4),
                                child: Text(item.checkOutLocation, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
