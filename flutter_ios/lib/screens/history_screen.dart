import 'package:flutter/material.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _isHardwareTab = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF1FF),
      appBar: AppBar(
        title: const Text('Dispatch & Stock History', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF11369E),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isHardwareTab ? const Color(0xFF11369E) : Colors.white,
                      foregroundColor: _isHardwareTab ? Colors.white : const Color(0xFF11369E),
                    ),
                    onPressed: () => setState(() => _isHardwareTab = true),
                    child: const Text('Hardware History'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !_isHardwareTab ? const Color(0xFF11369E) : Colors.white,
                      foregroundColor: !_isHardwareTab ? Colors.white : const Color(0xFF11369E),
                    ),
                    onPressed: () => setState(() => _isHardwareTab = false),
                    child: const Text('Aluminum History'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                _isHardwareTab ? 'Hardware Dispatch History' : 'Aluminum Material History (Alu_history)',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF11369E)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
