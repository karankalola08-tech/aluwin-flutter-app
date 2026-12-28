import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';
import '../models/hardware_item.dart';
import '../models/alu_section.dart';
import '../models/alu_section_size.dart';
import '../models/attendance_item.dart';
import '../models/dispatch_history_item.dart';
import '../models/alu_report_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('aluwinsolution.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE Attendance (
        Unique_Id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        user_name TEXT,
        date TEXT,
        check_in_time TEXT,
        check_in_location TEXT,
        check_out_time TEXT,
        check_out_location TEXT,
        total_hours TEXT,
        is_active INTEGER DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE hardware_item (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_name TEXT,
        categories TEXT,
        sub_categories TEXT,
        unit TEXT,
        qty INTEGER,
        is_active INTEGER DEFAULT 1,
        code TEXT,
        min_qty INTEGER DEFAULT 10,
        rate REAL DEFAULT 0.0,
        hsn INTEGER DEFAULT 0,
        gm_per_mtr REAL DEFAULT 0.0,
        date_of_update TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE alu_section (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        series_id INTEGER,
        code TEXT,
        name TEXT,
        weight REAL,
        total_perimeter REAL,
        coated_perimeter REAL,
        doi TEXT,
        is_active INTEGER DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE alu_section_sizes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        section_id INTEGER NOT NULL,
        size_value REAL NOT NULL,
        qty INTEGER DEFAULT 0,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE Dispatch_history (
        Unique_Id INTEGER PRIMARY KEY AUTOINCREMENT,
        Sub_categories_Id INTEGER,
        Old_Nos REAL,
        Nos REAL,
        New_Nos REAL,
        Dispatch_To TEXT,
        Site_Name TEXT,
        Remark TEXT,
        Date TEXT,
        doi TEXT,
        is_active INTEGER DEFAULT 1,
        User_Name TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE Alu_history (
        Unique_Id INTEGER PRIMARY KEY AUTOINCREMENT,
        Section_Id INTEGER,
        Size_Id INTEGER,
        Size_Value REAL,
        Old_Nos REAL,
        Nos REAL,
        New_Nos REAL,
        Dispatch_To TEXT,
        Site_Name TEXT,
        Remark TEXT,
        Date TEXT,
        doi TEXT,
        is_active INTEGER DEFAULT 1,
        User_Name TEXT
      )
    ''');
  }

  // Attendance Record Logic with Deduplication
  Future<String> recordAttendance(String username, String name, String date, String time, String location) async {
    final db = await instance.database;
    final normUsername = username.trim();
    final normDate = date.trim();

    final List<Map<String, dynamic>> maps = await db.query(
      'Attendance',
      where: 'LOWER(TRIM(username)) = LOWER(TRIM(?)) AND date = ? AND is_active = 1',
      whereArgs: [normUsername, normDate],
      orderBy: 'Unique_Id ASC',
    );

    if (maps.isNotEmpty) {
      final firstRecord = maps.first;
      final id = firstRecord['Unique_Id'] as int;
      final existingCheckInTime = firstRecord['check_in_time'] as String? ?? '-';
      final existingCheckInLoc = firstRecord['check_in_location'] as String? ?? '-';

      final checkInTime = _isVal(existingCheckInTime) ? existingCheckInTime : time;
      final checkInLoc = _isVal(existingCheckInLoc) ? existingCheckInLoc : location;
      final checkOutTime = _isVal(existingCheckInTime) ? time : '-';
      final checkOutLoc = _isVal(existingCheckInTime) ? location : '-';

      final totalHours = calculateTotalHours(checkInTime, checkOutTime);

      await db.update(
        'Attendance',
        {
          'check_in_time': checkInTime,
          'check_in_location': checkInLoc,
          'check_out_time': checkOutTime,
          'check_out_location': checkOutLoc,
          'total_hours': totalHours,
        },
        where: 'Unique_Id = ?',
        whereArgs: [id],
      );

      return _isVal(checkOutTime)
          ? 'Check-out attendance updated ($checkOutTime). Total: $totalHours'
          : 'Check-in attendance recorded successfully ($checkInTime).';
    } else {
      await db.insert('Attendance', {
        'username': normUsername,
        'user_name': name.trim(),
        'date': normDate,
        'check_in_time': time,
        'check_in_location': location,
        'check_out_time': '-',
        'check_out_location': '-',
        'total_hours': '-',
        'is_active': 1,
      });

      return 'Check-in attendance recorded successfully ($time).';
    }
  }

  static String calculateTotalHours(String inStr, String outStr) {
    if (!_isVal(inStr) || !_isVal(outStr)) return '-';
    try {
      final fmt = DateFormat('hh:mm a', 'en_US');
      final inDate = fmt.parse(inStr.trim());
      final outDate = fmt.parse(outStr.trim());
      var diffMs = outDate.millisecondsSinceEpoch - inDate.millisecondsSinceEpoch;
      if (diffMs < 0) diffMs += 24 * 60 * 60 * 1000;
      final totalMins = diffMs ~/ (1000 * 60);
      final hours = totalMins ~/ 60;
      final mins = totalMins % 60;
      return '$hours hrs $mins mins';
    } catch (_) {
      return '-';
    }
  }

  static bool _isVal(String? str) {
    return str != null && str.trim().isNotEmpty && str.trim() != '-';
  }

  Future<List<AttendanceItem>> getAllAttendanceHistory() async {
    final db = await instance.database;
    final maps = await db.query('Attendance', where: 'is_active = 1', orderBy: 'Unique_Id DESC');
    return maps.map((m) => AttendanceItem.fromMap(m)).toList();
  }

  Future<List<AluReportItem>> getAluReportItemsBySeries(String filterSeries) async {
    final db = await instance.database;
    var sql = '''
      SELECT sec.id AS section_id, sec.code AS section_code, sec.name AS section_name,
             sec.weight, sec.total_perimeter, sec.coated_perimeter, sec.doi,
             ser.name AS series_name,
             sz.id AS size_id, sz.size_value, sz.qty
      FROM alu_section sec
      LEFT JOIN series ser ON sec.series_id = ser.id
      LEFT JOIN alu_section_sizes sz ON sz.section_id = sec.id
      WHERE sec.is_active = 1
    ''';

    List<dynamic> args = [];
    if (filterSeries.isNotEmpty && filterSeries != 'All Aluminum Sections') {
      sql += ' AND LOWER(ser.name) = LOWER(?)';
      args.add(filterSeries);
    }
    sql += ' ORDER BY ser.name ASC, sec.name ASC, sz.size_value ASC';

    final List<Map<String, dynamic>> maps = await db.rawQuery(sql, args);
    return maps.map((m) {
      return AluReportItem(
        sectionId: m['section_id'] ?? 0,
        seriesName: m['series_name'] ?? 'General Series',
        sectionCode: m['section_code'] ?? '-',
        sectionName: m['section_name'] ?? '-',
        weight: (m['weight'] ?? 0.0).toDouble(),
        totalPerimeter: (m['total_perimeter'] ?? 0.0).toDouble(),
        coatedPerimeter: (m['coated_perimeter'] ?? 0.0).toDouble(),
        doi: m['doi'] ?? '-',
        sizeId: m['size_id'] ?? 0,
        sizeValue: (m['size_value'] ?? 0.0).toDouble(),
        qty: m['qty'] ?? 0,
      );
    }).toList();
  }
}
