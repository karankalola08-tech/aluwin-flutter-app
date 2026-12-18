import 'package:flutter/material.dart';
import '../models/hardware_item.dart';
import '../services/db_helper.dart';

class HardwareDispatchScreen extends StatefulWidget {
  const HardwareDispatchScreen({super.key});

  @override
  State<HardwareDispatchScreen> createState() => _HardwareDispatchScreenState();
}

class _HardwareDispatchScreenState extends State<HardwareDispatchScreen> {
  final _itemController = TextEditingController();
  final _unitController = TextEditingController();
  final _qtyController = TextEditingController();

  String _selectedCategory = 'Hardware';
  String _selectedSubCategory = 'Screws';

  void _submitDispatch() async {
    String itemName = _itemController.text.trim();
    String unit = _unitController.text.trim();
    int qty = int.tryParse(_qtyController.text.trim()) ?? 0;

    if (itemName.isEmpty || unit.isEmpty || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all dispatch details correctly.')),
      );
      return;
    }

    final item = HardwareItem(
      category: _selectedCategory,
      subCategory: _selectedSubCategory,
      itemName: itemName,
      unit: unit,
      quantity: qty,
      date: DateTime.now().toString().split(' ')[0],
    );

    await DBHelper.instance.insertHardware(item);

    _itemController.clear();
    _unitController.clear();
    _qtyController.clear();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hardware Dispatch Recorded Successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181818),
      appBar: AppBar(
        title: const Text('Hardware Dispatch'),
        backgroundColor: const Color(0xFF222222),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Category', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(8)),
              child: DropdownButton<String>(
                value: _selectedCategory,
                dropdownColor: const Color(0xFF2A2A2A),
                isExpanded: true,
                underline: const SizedBox(),
                style: const TextStyle(color: Colors.white),
                items: ['Hardware', 'Rubber', 'Pooja Items', 'Aluminium']
                    .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Item Name', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _itemController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'e.g. M4 Screw 25mm',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF2A2A2A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Unit', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _unitController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Pcs / Kg / Box',
                          hintStyle: const TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: const Color(0xFF2A2A2A),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Quantity', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _qtyController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: '100',
                          hintStyle: const TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: const Color(0xFF2A2A2A),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.send, color: Colors.black),
                label: const Text('SUBMIT DISPATCH', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                onPressed: _submitDispatch,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
