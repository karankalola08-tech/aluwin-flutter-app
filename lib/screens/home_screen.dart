import 'package:flutter/material.dart';
import '../services/session_manager.dart';
import '../services/firestore_sync_service.dart';
import 'login_screen.dart';
import 'camera_stamping_screen.dart';
import 'attendance_report_screen.dart';
import 'manage_categories_screen.dart';
import 'history_screen.dart';
import 'material_report_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _username = '';
  String _designation = '';

  @override
  void initState() {
    super.initState();
    _loadUserSession();
    FirestoreSyncService.initRealtimeSync();
  }

  Future<void> _loadUserSession() async {
    final user = await SessionManager.getUsername();
    final desig = await SessionManager.getDesignation();
    setState(() {
      _username = user;
      _designation = desig;
    });
  }

  void _handleLogout() async {
    await SessionManager.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gridItems = [
      {'title': 'Camera', 'icon': Icons.camera_alt, 'color': Colors.blue},
      {'title': 'Att Report', 'icon': Icons.assignment, 'color': Colors.indigo},
      {'title': 'Product Detail', 'icon': Icons.inventory_2, 'color': Colors.orange},
      {'title': 'Site Report', 'icon': Icons.note_add, 'color': Colors.teal},
      {'title': 'Upcoming Plans', 'icon': Icons.alt_route, 'color': Colors.purple},
      {'title': 'History', 'icon': Icons.history, 'color': Colors.green},
      {'title': 'Material Report', 'icon': Icons.analytics, 'color': Colors.deepOrange},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFEFF1FF),
      appBar: AppBar(
        title: const Text('Aluwin Solution', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF11369E),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF11369E).withOpacity(0.08),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFF11369E),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Column(
                  cross: CrossAxisAlignment.start,
                  children: [
                    Text(_username, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF11369E))),
                    Text(_designation, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              itemCount: gridItems.length,
              itemBuilder: (context, index) {
                final item = gridItems[index];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _onItemTap(index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item['icon'] as IconData, size: 42, color: item['color'] as Color),
                        const SizedBox(height: 10),
                        Text(
                          item['title'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF11369E)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _onItemTap(int index) async {
    switch (index) {
      case 0:
        Navigator.push(context, MaterialPageRoute(builder: (_) => const CameraStampingScreen()));
        break;
      case 1:
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceReportScreen()));
        break;
      case 2:
        final isAdmin = await SessionManager.isAdmin();
        if (!mounted) return;
        if (isAdmin) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageCategoriesScreen()));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Access Denied: Admin only')));
        }
        break;
      case 5:
        Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()));
        break;
      case 6:
        Navigator.push(context, MaterialPageRoute(builder: (_) => const MaterialReportScreen()));
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${gridItems[index]['title']} selected')));
    }
  }

  final gridItems = [
    {'title': 'Camera', 'icon': Icons.camera_alt, 'color': Colors.blue},
    {'title': 'Att Report', 'icon': Icons.assignment, 'color': Colors.indigo},
    {'title': 'Product Detail', 'icon': Icons.inventory_2, 'color': Colors.orange},
    {'title': 'Site Report', 'icon': Icons.note_add, 'color': Colors.teal},
    {'title': 'Upcoming Plans', 'icon': Icons.alt_route, 'color': Colors.purple},
    {'title': 'History', 'icon': Icons.history, 'color': Colors.green},
    {'title': 'Material Report', 'icon': Icons.analytics, 'color': Colors.deepOrange},
  ];
}
