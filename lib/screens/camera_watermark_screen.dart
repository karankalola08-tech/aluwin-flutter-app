import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../services/db_helper.dart';
import '../services/session_manager.dart';

class CameraWatermarkScreen extends StatefulWidget {
  const CameraWatermarkScreen({super.key});

  @override
  State<CameraWatermarkScreen> createState() => _CameraWatermarkScreenState();
}

class _CameraWatermarkScreenState extends State<CameraWatermarkScreen> {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  Position? _currentPosition;
  String _address = "Fetching GPS Location...";
  String _cityStateCountry = "";

  @override
  void initState() {
    super.initState();
    _initializeCameraAndLocation();
  }

  Future<void> _initializeCameraAndLocation() async {
    try {
      // 1. Fetch GPS Location
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission != LocationPermission.deniedForever) {
        Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        setState(() => _currentPosition = pos);
        _geocodeLocation(pos.latitude, pos.longitude);
      }

      // 2. Initialize Camera
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _controller = CameraController(
          cameras.first,
          ResolutionPreset.high,
          enableAudio: false,
        );
        await _controller!.initialize();
        if (mounted) {
          setState(() => _isCameraInitialized = true);
        }
      }
    } catch (e) {
      debugPrint("Camera/Location initialization error: $e");
    }
  }

  Future<void> _geocodeLocation(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        String locality = place.locality ?? place.subLocality ?? "";
        String adminArea = place.administrativeArea ?? "";
        String country = place.country ?? "";

        String csc = [locality, adminArea, country].where((element) => element.isNotEmpty).join(", ");
        if (country.toLowerCase() == 'india') csc += " 🇮🇳";

        String fullAddr = [
          place.street,
          place.subLocality,
          place.locality,
          place.administrativeArea,
          place.postalCode
        ].where((e) => e != null && e.isNotEmpty).join(", ");

        if (mounted) {
          setState(() {
            _cityStateCountry = csc;
            _address = fullAddr.isNotEmpty ? fullAddr : "Lat $lat, Long $lng";
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _address = "Lat ${lat.toStringAsFixed(6)}°, Long ${lng.toStringAsFixed(6)}°";
        });
      }
    }
  }

  Future<void> _takePhotoAndStamp() async {
    if (_controller == null || !_controller!.value.isInitialized || _isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final XFile photo = await _controller!.takePicture();
      final File imageFile = File(photo.path);
      final bytes = await imageFile.readAsBytes();
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image rawImage = frameInfo.image;

      // Draw Watermark using Canvas
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, rawImage.width.toDouble(), rawImage.height.toDouble()));

      // Draw Original Image
      canvas.drawImage(rawImage, Offset.zero, Paint());

      final double width = rawImage.width.toDouble();
      final double height = rawImage.height.toDouble();
      final double scale = (width / 1000.0).clamp(1.2, 3.0);

      DateTime now = DateTime.now();
      String timeStr = DateFormat('hh:mm a').format(now).toUpperCase();
      String dateStr = DateFormat('dd MMMM yyyy').format(now);
      String dayStr = DateFormat('EEEE').format(now);

      String username = await SessionManager.getUsername();
      String latLongStr = _currentPosition != null
          ? "Lat ${_currentPosition!.latitude.toStringAsFixed(6)}° Long ${_currentPosition!.longitude.toStringAsFixed(6)}°"
          : "";
      String noteStr = "Note : Captured by Aluwin Solution App ($username)";

      // Draw Bottom Dark Banner
      double boxHeight = 220.0 * scale;
      Paint bgPaint = Paint()..color = const Color(0xF0111111);
      canvas.drawRect(Rect.fromLTWH(0, height - boxHeight, width, boxHeight), bgPaint);

      // Text Paints
      double startX = 40.0 * scale;
      double currentY = height - boxHeight + (30.0 * scale);

      TextPainter timePainter = TextPainter(
        text: TextSpan(text: timeStr, style: TextStyle(color: Colors.white, fontSize: 48 * scale, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      timePainter.paint(canvas, Offset(startX, currentY));

      // Divider Line
      double dividerX = startX + timePainter.width + (18.0 * scale);
      Paint dividerPaint = Paint()
        ..color = Colors.amber
        ..strokeWidth = 5.0 * scale;
      canvas.drawLine(Offset(dividerX, currentY), Offset(dividerX, currentY + (50 * scale)), dividerPaint);

      // Date & Day
      double dateX = dividerX + (18.0 * scale);
      TextPainter datePainter = TextPainter(
        text: TextSpan(text: dateStr, style: TextStyle(color: Colors.white, fontSize: 22 * scale, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      datePainter.paint(canvas, Offset(dateX, currentY));

      TextPainter dayPainter = TextPainter(
        text: TextSpan(text: dayStr, style: TextStyle(color: Colors.white70, fontSize: 18 * scale)),
        textDirection: TextDirection.ltr,
      )..layout();
      dayPainter.paint(canvas, Offset(dateX, currentY + (24 * scale)));

      currentY += (60.0 * scale);

      // City / State / Country
      if (_cityStateCountry.isNotEmpty) {
        TextPainter cityPainter = TextPainter(
          text: TextSpan(text: _cityStateCountry, style: TextStyle(color: Colors.white, fontSize: 22 * scale, fontWeight: FontWeight.bold)),
          textDirection: TextDirection.ltr,
        )..layout();
        cityPainter.paint(canvas, Offset(startX, currentY));
        currentY += (28.0 * scale);
      }

      // Address
      TextPainter addrPainter = TextPainter(
        text: TextSpan(text: _address, style: TextStyle(color: Colors.white, fontSize: 18 * scale)),
        textDirection: TextDirection.ltr,
      )..layout();
      addrPainter.paint(canvas, Offset(startX, currentY));
      currentY += (24.0 * scale);

      // Lat/Long
      if (latLongStr.isNotEmpty) {
        TextPainter latPainter = TextPainter(
          text: TextSpan(text: latLongStr, style: TextStyle(color: Colors.amberAccent, fontSize: 18 * scale, fontWeight: FontWeight.w600)),
          textDirection: TextDirection.ltr,
        )..layout();
        latPainter.paint(canvas, Offset(startX, currentY));
        currentY += (24.0 * scale);
      }

      // Note
      TextPainter notePainter = TextPainter(
        text: TextSpan(text: noteStr, style: TextStyle(color: Colors.grey, fontSize: 16 * scale)),
        textDirection: TextDirection.ltr,
      )..layout();
      notePainter.paint(canvas, Offset(startX, currentY));

      // End Recording & Export Image
      final picture = recorder.endRecording();
      final ui.Image stampedUiImage = await picture.toImage(rawImage.width, rawImage.height);
      final ByteData? pngBytes = await stampedUiImage.toByteData(format: ui.ImageByteFormat.png);

      if (pngBytes != null) {
        final directory = await getApplicationDocumentsDirectory();
        final String stampedPath = '${directory.path}/Aluwin_${DateTime.now().millisecondsSinceEpoch}.png';
        final File stampedFile = File(stampedPath);
        await stampedFile.writeAsBytes(pngBytes.buffer.asUint8List());

        // Save Attendance Record to Database
        String attDateStr = DateFormat('dd-MM-yyyy').format(now);
        String fullLocRecord = "$_cityStateCountry, $_address ($latLongStr)";
        String msg = await DBHelper.instance.recordAttendance(
          username: username,
          name: username,
          date: attDateStr,
          time: timeStr,
          location: fullLocRecord,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
          await Share.shareXFiles([XFile(stampedPath)], text: 'Aluwin Solution Site Photo Stamped');
        }
      }
    } catch (e) {
      debugPrint("Error stamping photo: $e");
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Camera with Watermark'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: _isCameraInitialized
          ? Stack(
              children: [
                Positioned.fill(child: CameraPreview(_controller!)),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.black.withOpacity(0.7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _cityStateCountry.isNotEmpty ? _cityStateCountry : "Current Location",
                          style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(_address, style: const TextStyle(color: Colors.white, fontSize: 13)),
                        const SizedBox(height: 16),
                        Center(
                          child: InkWell(
                            onTap: _isProcessing ? null : _takePhotoAndStamp,
                            child: Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.amber,
                                border: Border.all(color: Colors.white, width: 4),
                              ),
                              child: _isProcessing
                                  ? const CircularProgressIndicator(color: Colors.black)
                                  : const Icon(Icons.camera_alt, color: Colors.black, size: 36),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator(color: Colors.amber)),
    );
  }
}
