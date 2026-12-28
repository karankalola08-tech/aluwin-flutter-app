import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../services/session_manager.dart';
import '../services/database_helper.dart';
import '../services/firestore_sync_service.dart';

class CameraStampingScreen extends StatefulWidget {
  const CameraStampingScreen({super.key});

  @override
  State<CameraStampingScreen> createState() => _CameraStampingScreenState();
}

class _CameraStampingScreenState extends State<CameraStampingScreen> {
  bool _isProcessing = false;

  Future<void> _captureAndStamp() async {
    setState(() => _isProcessing = true);
    try {
      final picker = ImagePicker();
      final XFile? photo = await picker.pickImage(source: ImageSource.camera);

      if (photo == null) {
        setState(() => _isProcessing = false);
        return;
      }

      // Location fetching
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      Position? position;
      String address = 'Location unavailable';

      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        try {
          List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            address = '${p.street}, ${p.locality}, ${p.administrativeArea}, ${p.country}';
          }
        } catch (_) {
          address = 'Lat ${position.latitude.toStringAsFixed(6)}° Long ${position.longitude.toStringAsFixed(6)}°';
        }
      }

      final now = DateTime.now();
      final dateStr = DateFormat('dd-MM-yyyy').format(now);
      final timeStr = DateFormat('hh:mm a').format(now).toUpperCase();
      final username = await SessionManager.getUsername();

      var locationString = address;
      if (position != null) {
        locationString += ' (Lat ${position.latitude.toStringAsFixed(6)}° Long ${position.longitude.toStringAsFixed(6)}°)';
      }

      // Save to SQLite
      final resultMsg = await DatabaseHelper.instance.recordAttendance(
        username,
        username,
        dateStr,
        timeStr,
        locationString,
      );

      // Sync to Cloud Firestore
      await FirestoreSyncService.syncAttendanceToCloud(
        username: username,
        name: username,
        date: dateStr,
        checkInTime: timeStr,
        checkInLocation: locationString,
        checkOutTime: '-',
        checkOutLocation: '-',
        totalHours: '-',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resultMsg)));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF1FF),
      appBar: AppBar(
        title: const Text('Attendance Camera', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF11369E),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_enhance, size: 80, color: Color(0xFF11369E)),
              const SizedBox(height: 16),
              const Text(
                'Capture Attendance Photo',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF11369E)),
              ),
              const SizedBox(height: 8),
              const Text(
                'Photo will automatically be stamped with date, time, location, and record Check In or Check Out for today.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF11369E),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _isProcessing ? null : _captureAndStamp,
                  icon: const Icon(Icons.camera_alt, color: Colors.white),
                  label: _isProcessing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('CAPTURE PHOTO', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
