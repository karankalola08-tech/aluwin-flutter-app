import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'session_manager.dart';
import 'database_helper.dart';

class FirestoreSyncService {
  static FirebaseFirestore? get _db {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      debugPrint('Firestore instance error: $e');
      return null;
    }
  }

  static void initRealtimeSync() {
    try {
      if (_db == null) return;
      _listenToAluRate();
      _listenToAttendance();
      _listenToAluSectionSizes();
      _listenToAluDispatchHistory();
    } catch (e) {
      debugPrint('initRealtimeSync error: $e');
    }
  }

  static void _listenToAluRate() {
    try {
      _db?.collection('settings').doc('alu_config').snapshots().listen((snapshot) {
        if (snapshot.exists && snapshot.data() != null) {
          final data = snapshot.data()!;
          final rateStr = data['alu_rate']?.toString();
          if (rateStr != null && rateStr.trim().isNotEmpty) {
            SessionManager.saveAluRate(rateStr);
          }
        }
      }, onError: (e) {
        debugPrint('Cloud Alu Rate listener error: $e');
      });
    } catch (e) {
      debugPrint('Listen to Alu Rate error: $e');
    }
  }

  static Future<void> updateAluRateInCloud(String rate) async {
    try {
      if (_db == null) return;
      await _db!.collection('settings').doc('alu_config').set({
        'alu_rate': rate.trim(),
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error updating cloud alu rate: $e');
    }
  }

  static Future<void> syncAttendanceToCloud({
    required String username,
    required String name,
    required String date,
    required String checkInTime,
    required String checkInLocation,
    required String checkOutTime,
    required String checkOutLocation,
    required String totalHours,
  }) async {
    try {
      if (_db == null) return;
      final cleanUsername = username.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');
      final cleanDate = date.trim().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      final docId = '${cleanUsername}_$cleanDate';

      final Map<String, dynamic> data = {
        'username': username.trim(),
        'name': name.trim(),
        'date': date.trim(),
        'check_in_time': checkInTime,
        'check_in_location': checkInLocation,
        'check_out_time': checkOutTime,
        'check_out_location': checkOutLocation,
        'total_hours': totalHours,
        'is_active': 1,
        'updated_at': FieldValue.serverTimestamp(),
      };

      await _db!.collection('attendance').doc(docId).set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error syncing attendance to cloud: $e');
    }
  }

  static void _listenToAttendance() {
    try {
      _db?.collection('attendance').snapshots().listen((snapshot) async {
        for (var doc in snapshot.docs) {
          final data = doc.data();
          final username = data['username']?.toString();
          final date = data['date']?.toString();
          if (username != null && date != null) {
            await DatabaseHelper.instance.recordAttendance(
              username,
              data['name']?.toString() ?? username,
              date,
              data['check_in_time']?.toString() ?? '-',
              data['check_in_location']?.toString() ?? '-',
            );
          }
        }
      });
    } catch (e) {
      debugPrint('Listen to attendance error: $e');
    }
  }

  static void _listenToAluSectionSizes() {
    try {
      _db?.collection('alu_section_sizes').snapshots().listen((snapshot) async {
        final db = await DatabaseHelper.instance.database;
        for (var doc in snapshot.docs) {
          final data = doc.data();
          final id = data['id'];
          final secId = data['section_id'];
          final sizeVal = data['size_value'];
          final qty = data['qty'];

          if (id != null && secId != null && sizeVal != null) {
            await db.insert(
              'alu_section_sizes',
              {
                'id': id,
                'section_id': secId,
                'size_value': sizeVal,
                'qty': qty ?? 0,
                'created_at': data['created_at'] ?? '',
              },
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }
      });
    } catch (e) {
      debugPrint('Listen to section sizes error: $e');
    }
  }

  static void _listenToAluDispatchHistory() {
    try {
      _db?.collection('alu_dispatch_history').snapshots().listen((snapshot) async {
        final db = await DatabaseHelper.instance.database;
        for (var doc in snapshot.docs) {
          final data = doc.data();
          final secId = data['section_id'];
          final sizeId = data['size_id'];
          final doi = data['doi'];

          if (secId != null && sizeId != null && doi != null) {
            final maps = await db.query(
              'Alu_history',
              where: 'Section_Id = ? AND Size_Id = ? AND doi = ?',
              whereArgs: [secId, sizeId, doi],
            );
            if (maps.isEmpty) {
              await db.insert('Alu_history', {
                'Section_Id': secId,
                'Size_Id': sizeId,
                'Size_Value': data['size_value'] ?? 0.0,
                'Old_Nos': data['old_nos'] ?? 0.0,
                'Nos': data['nos'] ?? 0.0,
                'New_Nos': data['new_nos'] ?? 0.0,
                'Dispatch_To': data['dispatch_to'] ?? '',
                'Site_Name': data['site_name'] ?? '',
                'Remark': data['remark'] ?? '',
                'Date': data['date'] ?? '',
                'doi': doi,
                'is_active': 1,
                'User_Name': data['user_name'] ?? '',
              });
            }
          }
        }
      });
    } catch (e) {
      debugPrint('Listen to dispatch history error: $e');
    }
  }

  static Future<void> syncAluSectionSizeQty(int sizeId, int sectionId, double sizeValue, int newQty) async {
    try {
      if (_db == null) return;
      await _db!.collection('alu_section_sizes').doc(sizeId.toString()).set({
        'id': sizeId,
        'section_id': sectionId,
        'size_value': sizeValue,
        'qty': newQty,
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error syncing size qty to cloud: $e');
    }
  }

  static Future<void> syncAluDispatchHistoryToCloud({
    required int sectionId,
    required int sizeId,
    required double sizeValue,
    required double oldNos,
    required double nos,
    required double newNos,
    required String dispatchTo,
    required String siteName,
    required String remark,
    required String date,
    required String doi,
  }) async {
    try {
      if (_db == null) return;
      await _db!.collection('alu_dispatch_history').add({
        'section_id': sectionId,
        'size_id': sizeId,
        'size_value': sizeValue,
        'old_nos': oldNos,
        'nos': nos,
        'new_nos': newNos,
        'dispatch_to': dispatchTo,
        'site_name': siteName,
        'remark': remark,
        'date': date,
        'doi': doi,
        'is_active': 1,
        'user_name': dispatchTo,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error syncing alu dispatch history to cloud: $e');
    }
  }
}
