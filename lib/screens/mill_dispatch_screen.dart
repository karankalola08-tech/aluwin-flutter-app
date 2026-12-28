import 'package:flutter/material.dart';

class MillDispatchScreen extends StatefulWidget {
  final int rowsCount;
  const MillDispatchScreen({super.key, required this.rowsCount});

  @override
  State<MillDispatchScreen> createState() => _MillDispatchScreenState();
}

class _MillDispatchScreenState extends State<MillDispatchScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF1FF),
      appBar: AppBar(
        title: const Text('Mill Dispatch', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF11369E),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Dispatching ${widget.rowsCount} Section Rows', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF11369E))),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: widget.rowsCount,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Row ${index + 1}: Select Section & Size', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF11369E))),
                          const SizedBox(height: 8),
                          const TextField(
                            decoration: InputDecoration(hintText: 'Enter Dispatch Quantity', border: OutlineInputBorder()),
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF11369E)),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mill Dispatch submitted successfully!')));
                  Navigator.pop(context);
                },
                child: const Text('Submit Mill Dispatch', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
