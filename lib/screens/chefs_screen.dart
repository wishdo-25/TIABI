import 'package:flutter/material.dart';

import '../theme/tiabi_theme.dart';
import '../widgets/chef_card.dart';
import '../widgets/tiabi_drawer.dart';
import '../services/api_service.dart';

class ChefsScreen extends StatefulWidget {
  const ChefsScreen({super.key});

  @override
  State<ChefsScreen> createState() => _ChefsScreenState();
}

class _ChefsScreenState extends State<ChefsScreen> {
  bool _showResults = false;
  bool _isLoading = false;

  final _foodCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();

  String? _selectedTime;

  List<dynamic> _dishes = [];

  final Set<int> _sendingOrders = {};

  // Maximum preparation time options
  static const List<String> _times = [
    'Max 30 min',
    'Max 60 min',
    'Max 90 min',
    'No time limit',
  ];

  // Convert the selected dropdown label into minutes.
  // 999999 represents no practical time restriction.
  int? _getMaxDuration() {
    switch (_selectedTime) {
      case 'Max 30 min':
        return 30;

      case 'Max 60 min':
        return 60;

      case 'Max 90 min':
        return 90;

      case 'No time limit':
        return 999999;

      default:
        return null;
    }
  }

  @override
  void dispose() {
    _foodCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  // Search field decoration
  InputDecoration _pillDecoration(String hint) {
    return InputDecoration(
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
  }

  // Search dishes using the backend API
  Future<void> _searchDishes() async {
    final foodName = _foodCtrl.text.trim();

    // Validate food name
    if (foodName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a food name.')),
      );
      return;
    }

    // Validate budget
    if (_budgetCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your maximum budget.')),
      );
      return;
    }

    final double? maxBudget = double.tryParse(_budgetCtrl.text.trim());

    if (maxBudget == null || maxBudget < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid budget.')),
      );
      return;
    }

    // Validate preparation time
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a maximum preparation time.'),
        ),
      );
      return;
    }

    final int? maxDuration = _getMaxDuration();

    if (maxDuration == null) {
      return;
    }

    setState(() {
      _isLoading = true;
      _showResults = true;
      _dishes = [];
    });

    try {
      final results = await ApiService.searchDishes(
        dishname: foodName,
        maxBudget: maxBudget,
        maxDuration: maxDuration,
      );

      if (!mounted) return;

      setState(() {
        _dishes = results;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Search failed: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Send an order to the chef
  Future<void> _sendOrder(int dishId) async {
    if (_sendingOrders.contains(dishId)) return;

    setState(() {
      _sendingOrders.add(dishId);
    });

    try {
      await ApiService.createOrder(dishId: dishId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your order has been sent successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not send order: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _sendingOrders.remove(dishId);
        });
      }
    }
  }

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

  // Search form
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
              icon: const Icon(
                Icons.menu,
                size: 24,
                color: TiabiColors.inkText,
              ),
              onPressed: () {
                Scaffold.of(ctx).openDrawer();
              },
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

                // Food name
                const Text(
                  'Food name',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: TiabiColors.inkText,
                  ),
                ),

                const SizedBox(height: 6),

                TextField(
                  controller: _foodCtrl,
                  decoration: _pillDecoration('e.g. Couscous'),
                ),

                const SizedBox(height: 14),

                // Maximum budget
                const Text(
                  'Maximum budget (DA)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: TiabiColors.inkText,
                  ),
                ),

                const SizedBox(height: 6),

                TextField(
                  controller: _budgetCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _pillDecoration('Enter your maximum budget'),
                ),

                const SizedBox(height: 14),

                // Maximum preparation time
                const Text(
                  'Maximum preparation time',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: TiabiColors.inkText,
                  ),
                ),

                const SizedBox(height: 6),

                DropdownButtonFormField<String>(
                  value: _selectedTime,
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    color: TiabiColors.inkText,
                  ),
                  hint: const Text(
                    'Select a time',
                    style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                  ),
                  decoration: _pillDecoration('Select a time'),
                  items: _times.map((time) {
                    return DropdownMenuItem<String>(
                      value: time,
                      child: Text(time),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedTime = value;
                    });
                  },
                ),

                const SizedBox(height: 20),

                // Find chefs button
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _searchDishes,
                    icon: const Icon(Icons.search, size: 18),
                    label: const Text(
                      'Find Chefs',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TiabiColors.forestGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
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

  // Search results
  Widget _buildResultsView() {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            padding: const EdgeInsets.fromLTRB(16, 8, 0, 0),
            icon: const Icon(Icons.arrow_back, color: TiabiColors.inkText),
            onPressed: () {
              setState(() {
                _showResults = false;
              });
            },
          ),
        ),

        // Loading indicator
        if (_isLoading)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        // No results
        else if (_dishes.isEmpty)
          const Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No dishes found. Try changing your search.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TiabiColors.inkText, fontSize: 14),
                ),
              ),
            ),
          )
        // Display dishes
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              itemCount: _dishes.length,
              itemBuilder: (context, index) {
                final dish = _dishes[index];

                final chef = dish['chef'] is Map
                    ? Map<String, dynamic>.from(dish['chef'])
                    : <String, dynamic>{};

                final int? dishId = int.tryParse(dish['dish_id'].toString());

                if (dishId == null) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ChefCard(
                    name: '${dish['dishname']} • ${chef['username'] ?? 'Chef'}',
                    isVerified: false,
                    phone: 'Not available',
                    duration: '${dish['duration']} min',
                    priceDa: '${dish['budget']} DA',
                    location: chef['location'] ?? 'Not specified',
                    avatarUrl: chef['profile_image'] ?? '',

                    onViewProfile: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Chef profile details are not available yet.',
                          ),
                        ),
                      );
                    },

                    onSendRequest: _sendingOrders.contains(dishId)
                        ? () {}
                        : () => _sendOrder(dishId),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
