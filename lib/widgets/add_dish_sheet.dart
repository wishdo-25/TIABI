import 'package:flutter/material.dart';

class AddDishSheet extends StatefulWidget {
  const AddDishSheet({super.key});

  @override
  State<AddDishSheet> createState() => _AddDishSheetState();
}

class _AddDishSheetState extends State<AddDishSheet> {
  final _formKey = GlobalKey<FormState>();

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

  InputDecoration _pillInput(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF5F5F5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final dishData = {
      'name': _nameCtrl.text.trim(),
      'duration': int.parse(_durationCtrl.text.trim()),
      'budget': double.parse(_budgetCtrl.text.trim()),
    };

    Navigator.pop(context, dishData);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Add a New Dish',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              const Text(
                'Dish Name',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: _nameCtrl,
                decoration: _pillInput('Enter dish name'),
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Enter at least 2 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Preparation Duration (minutes)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: _durationCtrl,
                keyboardType: TextInputType.number,
                decoration: _pillInput('e.g. 30'),
                validator: (value) {
                  final duration = int.tryParse(value ?? '');

                  if (duration == null || duration <= 0) {
                    return 'Enter a valid duration in minutes';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Price (DA)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: _budgetCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _pillInput('e.g. 450'),
                validator: (value) {
                  final budget = double.tryParse(value ?? '');

                  if (budget == null || budget < 0) {
                    return 'Enter a valid price';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3A806B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Add Dish',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
