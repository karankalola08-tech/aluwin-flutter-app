import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/attendance_item.dart';
import '../models/hardware_item.dart';
import '../models/user_model.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('aluwin_check.db');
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
    // Users table
    await db.execute('''
      CREATE TABLE site_engineers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE,
        password TEXT,
        designation TEXT
      )
    ''');

    // Attendance table
    await db.execute('''
      CREATE TABLE attendance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        name TEXT,
        date TEXT,
        check_in_time TEXT,
        check_in_location TEXT,
        check_out_time TEXT,
        check_out_location TEXT
      )
    ''');

    // Hardware table
    await db.execute('''
      CREATE TABLE hardware_dispatch (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT,
        sub_category TEXT,
        item_name TEXT,
        unit TEXT,
        quantity INTEGER,
        date TEXT
      )
    ''');

    // Insert initial demo user
    await db.insert('site_engineers', {
      'username': 'admin',
      'password': '123',
      'designation': 'Senior Site Engineer',
    });
  }

  // --- Attendance Operations ---
  Future<String> recordAttendance({
    required String username,
    required String name,
    required String date,
    required String time,
    required String location,
  }) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> existing = await db.query(
      'attendance',
      where: 'username = ? AND date = ?',
      whereArgs: [username, date],
    );

    if (existing.isNotEmpty) {
      final id = existing.first['id'];
      final currentCheckOut = existing.first['check_out_time'];
      if (currentCheckOut != null && currentCheckOut != '-' && currentCheckOut.toString().isNotEmpty) {
        return "Attendance already completed for today.";
      }
      await db.update(
        'attendance',
        {
          'check_out_time': time,
          'check_out_location': location,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      return "Check-Out recorded successfully!";
    } else {
      await db.insert('attendance', {
        'username': username,
        'name': name,
        'date': date,
        'check_in_time': time,
        'check_in_location': location,
        'check_out_time': '-',
        'check_out_location': '-',
      });
      return "Check-In recorded successfully!";
    }
  }

  Future<List<AttendanceItem>> getAttendanceReport({String? usernameFilter, String? dateFilter}) async {
    final db = await instance.database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (usernameFilter != null && usernameFilter.isNotEmpty) {
      whereClause += 'username LIKE ?';
      whereArgs.add('%$usernameFilter%');
    }
    if (dateFilter != null && dateFilter.isNotEmpty) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 'date = ?';
      whereArgs.add(dateFilter);
    }

    final result = await db.query(
      'attendance',
      where: whereClause.isEmpty ? null : whereClause,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'id DESC',
    );

    return result.map((json) => AttendanceItem.fromMap(json)).toList();
  }

  // --- User Operations ---
  Future<UserModel?> loginUser(String username, String password) async {
    final db = await instance.database;
    final res = await db.query(
      'site_engineers',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (res.isNotEmpty) {
      return UserModel.fromMap(res.first);
    }
    return null;
  }

  // --- Hardware Operations ---
  Future<int> insertHardware(HardwareItem item) async {
    final db = await instance.database;
    return await db.insert('hardware_dispatch', item.toMap());
  }

  Future<List<HardwareItem>> getHardwareList() async {
    final db = await instance.database;
    final result = await db.query('hardware_dispatch', orderBy: 'id DESC');
    return result.map((json) => HardwareItem.fromMap(json)).toList();
  }
}
