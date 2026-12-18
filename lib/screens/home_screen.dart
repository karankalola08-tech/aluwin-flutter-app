import 'package:flutter/material.dart';
import '../services/session_manager.dart';
import 'camera_watermark_screen.dart';
import 'attendance_report_screen.dart';
import 'hardware_dispatch_screen.dart';
import 'material_report_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _username = "User";
  String _designation = "Site Engineer";

  @override
  void initState() {
    super.initState();
    _loadUserSession();
  }

  void _loadUserSession() async {
    String u = await SessionManager.getUsername();
    String d = await SessionManager.getDesignation();
    setState(() {
      _username = u;
      _designation = d;
    });
  }

  void _logout() async {
    await SessionManager.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {'title': 'Camera', 'icon': Icons.camera_alt, 'color': Colors.amber, 'screen': const CameraWatermarkScreen()},
      {'title': 'Att Report', 'icon': Icons.assignment, 'color': Colors.blueAccent, 'screen': const AttendanceReportScreen()},
      {'title': 'Hardware Dispatch', 'icon': Icons.build, 'color': Colors.orangeAccent, 'screen': const HardwareDispatchScreen()},
      {'title': 'Site Report', 'icon': Icons.business, 'color': Colors.teal, 'screen': const MaterialReportScreen()},
      {'title': 'Upcoming Plans', 'icon': Icons.calendar_month, 'color': Colors.purpleAccent, 'screen': const MaterialReportScreen()},
      {'title': 'History Statement', 'icon': Icons.history, 'color': Colors.green, 'screen': const AttendanceReportScreen()},
      {'title': 'Material Report', 'icon': Icons.inventory, 'color': Colors.redAccent, 'screen': const MaterialReportScreen()},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        title: Text(_username),
        backgroundColor: const Color(0xFF222222),
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF1E1E1E),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF2A2A2A)),
              accountName: Text(_username, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              accountEmail: Text(_designation, style: const TextStyle(color: Colors.amber)),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.amber,
                child: Icon(Icons.person, size: 40, color: Colors.black),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Colors.amber),
              title: const Text('Home', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.amber),
              title: const Text('Camera Watermark', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CameraWatermarkScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment, color: Colors.amber),
              title: const Text('Attendance Report', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AttendanceReportScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.build, color: Colors.amber),
              title: const Text('Hardware Dispatch', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const HardwareDispatchScreen()));
              },
            ),
            const Divider(color: Colors.white24),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
        ),
        itemCount: menuItems.length,
        itemBuilder: (context, index) {
          final item = menuItems[index];
          return InkWell(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => item['screen']));
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF222222),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 6, offset: const Offset(0, 3)),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: (item['color'] as Color).withOpacity(0.2),
                    child: Icon(item['icon'] as IconData, size: 30, color: item['color'] as Color),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item['title'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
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
