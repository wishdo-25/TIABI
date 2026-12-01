import 'package:flutter/material.dart';
import '../theme/tiabi_theme.dart';

class AddDishSheet extends StatefulWidget {
  const AddDishSheet({super.key});

  @override
  State<AddDishSheet> createState() => _AddDishSheetState();
}

class _AddDishSheetState extends State<AddDishSheet> {
  final _nameCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _durationCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  InputDecoration _pillInput(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: TiabiColors.borderGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: TiabiColors.forestGreen, width: 1.4),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      padding: EdgeInsets.fromLTRB(18, 14, 18, 18 + inset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Color(0xFF1F2937)),
              ),
            ),
            const Text('Dish name', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextField(controller: _nameCtrl, decoration: _pillInput('Enter dish name')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Duration', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      TextField(controller: _durationCtrl, decoration: _pillInput('e.g. 30 min')),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Budget (DA)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _budgetCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _pillInput('e.g. 500 DA'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, {
                  'name': _nameCtrl.text.trim(),
                  'duration': _durationCtrl.text.trim(),
                  'budget': _budgetCtrl.text.trim(),
                }),
                style: ElevatedButton.styleFrom(
                  backgroundColor: TiabiColors.forestGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('Add', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
