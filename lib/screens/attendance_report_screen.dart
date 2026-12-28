import 'package:flutter/material.dart';
import '../models/attendance_item.dart';
import '../services/database_helper.dart';

class AttendanceReportScreen extends StatefulWidget {
  const AttendanceReportScreen({super.key});

  @override
  State<AttendanceReportScreen> createState() => _AttendanceReportScreenState();
}

class _AttendanceReportScreenState extends State<AttendanceReportScreen> {
  List<AttendanceItem> _list = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await DatabaseHelper.instance.getAllAttendanceHistory();
    setState(() {
      _list = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF1FF),
      appBar: AppBar(
        title: const Text('Attendance Report', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF11369E),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _list.isEmpty
              ? const Center(child: Text('No attendance records found.'))
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: DataTable(
                      headingRowColor: MaterialStateProperty.all(const Color(0xFF11369E)),
                      columns: const [
                        DataColumn(label: Text('User', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Date', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Check In Time', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Check In Location', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Check Out Time', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Check Out Location', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Total Hours', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      ],
                      rows: _list.map((item) {
                        return DataRow(
                          cells: [
                            DataCell(Text(item.name.isNotEmpty ? item.name : item.username, style: const TextStyle(fontWeight: FontWeight.bold))),
                            DataCell(Text(item.date)),
                            DataCell(Text(item.checkInTime)),
                            DataCell(Text(item.checkInLocation)),
                            DataCell(Text(item.checkOutTime)),
                            DataCell(Text(item.checkOutLocation)),
                            DataCell(Text(item.totalHours, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
    );
  }
}
