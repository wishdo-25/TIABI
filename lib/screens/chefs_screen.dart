import 'package:flutter/material.dart';
import '../theme/tiabi_theme.dart';
import '../widgets/chef_card.dart';
import '../widgets/tiabi_drawer.dart';

class ChefsScreen extends StatefulWidget {
  const ChefsScreen({super.key});

  @override
  State<ChefsScreen> createState() => _ChefsScreenState();
}

class _ChefsScreenState extends State<ChefsScreen> {
  bool _showResults = false;
  final _foodCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  String? _selectedTime;

  static const _times = ['Under 30 min', '30 - 60 min', '60 - 90 min', '90+ min'];

  @override
  void dispose() {
    _foodCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  InputDecoration _pillDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: TiabiColors.borderGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFF1D8FE1), width: 1.6),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const TiabiDrawer(),
      body: SafeArea(
        child: _showResults ? _buildResultsView() : _buildSearchForm(),
      ),
    );
  }

  Widget _buildSearchForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Builder(
            builder: (ctx) => IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.menu, size: 24, color: TiabiColors.inkText),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFECECEC)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    'What are you craving ?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: TiabiColors.inkText,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Food name',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: TiabiColors.inkText),
                ),
                const SizedBox(height: 6),
                TextField(controller: _foodCtrl, decoration: _pillDecoration('e.g. Couscous')),
                const SizedBox(height: 14),
                const Text(
                  'Maximum budget (DA)',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: TiabiColors.inkText),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _budgetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _pillDecoration('Enter your budget (Optional)'),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Maximum preparation time',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: TiabiColors.inkText),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedTime,
                  icon: const Icon(Icons.arrow_drop_down, color: TiabiColors.inkText),
                  hint: const Text('Select a time', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13)),
                  decoration: _pillDecoration('Select a time'),
                  items: _times.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setState(() => _selectedTime = v),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: () => setState(() => _showResults = true),
                    icon: const Icon(Icons.search, size: 18),
                    label: const Text('Find Chefs', style: TextStyle(fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TiabiColors.forestGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.arrow_back, color: TiabiColors.inkText),
            onPressed: () => setState(() => _showResults = false),
          ),
        ),
        const SizedBox(height: 10),
        ChefCard(
          name: 'Chef Sarah',
          isVerified: true,
          phone: '06 66 66 66 66',
          duration: '25 min',
          priceDa: '1200 DA',
          location: 'Constantine',
          avatarUrl: '',
          onViewProfile: () {},
          onSendRequest: () {},
        ),
        const SizedBox(height: 12),
        ChefCard(
          name: 'Chef Karim',
          phone: '06 66 66 66 66',
          duration: '75 min',
          priceDa: '1800 DA',
          location: 'Constantine',
          avatarUrl: '',
          onViewProfile: () {},
          onSendRequest: () {},
        ),
      ],
    );
  }
}
