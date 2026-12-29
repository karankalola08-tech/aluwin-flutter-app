import 'package:flutter/material.dart';
import '../services/session_manager.dart';
import '../services/firestore_sync_service.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  String _aluRate = '0';

  @override
  void initState() {
    super.initState();
    _loadAluRate();
  }

  Future<void> _loadAluRate() async {
    final rate = await SessionManager.getAluRate();
    setState(() => _aluRate = rate);
  }

  void _showSetAluRateDialog() {
    final controller = TextEditingController(text: _aluRate);

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Set Aluminum Rate (₹/Kg)', style: TextStyle(color: Color(0xFF11369E), fontWeight: FontWeight.bold)),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Enter Rate per Kg (₹)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF11369E)),
              onPressed: () async {
                final input = controller.text.trim();
                final rateNum = double.tryParse(input) ?? 0.0;
                final formatted = (rateNum % 1 == 0) ? rateNum.toStringAsFixed(0) : rateNum.toStringAsFixed(2);

                await SessionManager.saveAluRate(formatted);
                await FirestoreSyncService.updateAluRateInCloud(formatted);

                setState(() => _aluRate = formatted);
                if (!mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Aluminum Rate updated to ₹ $formatted')),
                );
              },
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF1FF),
      appBar: AppBar(
        title: const Text('Manage Categories', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF11369E),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: const [
                    Icon(Icons.admin_panel_settings, color: Color(0xFF11369E), size: 32),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Admin Category & Product Management',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF11369E)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Expanded(
              child: Center(
                child: Text('Hardware and Aluminum Material Categories Management', style: TextStyle(color: Colors.black54)),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showSetAluRateDialog,
        backgroundColor: const Color(0xFF11369E),
        icon: const Icon(Icons.inventory, color: Colors.white),
        label: Text(
          'Alu. Rate $_aluRate',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14),
        ),
      ),
    );
  }
}
