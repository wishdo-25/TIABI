import 'package:flutter/material.dart';

import '../theme/tiabi_theme.dart';
import '../widgets/recipe_card.dart';
import '../widgets/tiabi_drawer.dart';
import '../services/api_service.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _selectedCategory = 0;

  final _searchCtrl = TextEditingController();

  List<Map<String, dynamic>> _recipes = [];

  bool _isLoading = true;
  String? _errorMessage;

  static const _categories = [
    ('All', Icons.restaurant),
    ('Breakfast', Icons.wb_sunny_outlined),
    ('Lunch', Icons.soup_kitchen_outlined),
    ('Dinner', Icons.nightlight_outlined),
    ('Dessert', Icons.cake_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final recipes = await ApiService.getExploreRecipes(
        search: _searchCtrl.text,
        category: _selectedCategory == 0
            ? null
            : _categories[_selectedCategory].$1.toLowerCase(),
      );

      if (!mounted) return;

      setState(() {
        _recipes = recipes;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const TiabiDrawer(),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          children: [
            // Menu button.
            Align(
              alignment: Alignment.centerLeft,
              child: Builder(
                builder: (ctx) => IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.menu,
                    size: 24,
                    color: TiabiColors.inkText,
                  ),
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Search field (search functionality will be added next).
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search for a recipe',
                hintStyle: const TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 13.5,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF9CA3AF),
                  size: 20,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.tune,
                    color: Color(0xFF374151),
                    size: 20,
                  ),
                  onPressed: () {},
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: TiabiColors.borderGrey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(
                    color: TiabiColors.forestGreen,
                    width: 1.4,
                  ),
                ),
              ),
              onChanged: (value) {
                _loadRecipes();
              },
            ),

            const SizedBox(height: 12),

            // Categories.
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final active = index == _selectedCategory;
                  final (label, icon) = _categories[index];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = index;
                      });
                      _loadRecipes();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: active
                            ? TiabiColors.emeraldGreen
                            : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icon,
                            size: 14,
                            color: active ? Colors.white : TiabiColors.inkText,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: active
                                  ? Colors.white
                                  : TiabiColors.inkText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 14),

            // Loading indicator.
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(
                  child: CircularProgressIndicator(
                    color: TiabiColors.forestGreen,
                  ),
                ),
              )
            // Error message.
            else if (_errorMessage != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 50),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 40,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 10),
                      const Text('Could not load recipes'),
                      const SizedBox(height: 8),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: TiabiColors.mutedText,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _loadRecipes,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              )
            // No recipes found.
            else if (_recipes.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.restaurant_outlined,
                        size: 45,
                        color: Color(0xFF9CA3AF),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No recipes available yet',
                        style: TextStyle(color: TiabiColors.mutedText),
                      ),
                    ],
                  ),
                ),
              )
            // Display recipes from the database.
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _recipes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.56,
                ),
                itemBuilder: (context, index) {
                  final recipe = _recipes[index];

                  final category = recipe['category']?.toString() ?? '';

                  return RecipeCard(
                    title:
                        recipe['recipename']?.toString() ?? 'Untitled recipe',
                    duration: '${recipe['duration'] ?? 0} min',
                    priceDa: '${recipe['budget'] ?? 0} DA',
                    category: category.isNotEmpty
                        ? category[0].toUpperCase() + category.substring(1)
                        : 'Other',
                    categoryIcon: _getCategoryIcon(category),
                    imageAssetOrUrl: recipe['photo']?.toString() ?? '',
                    onViewDetails: () {
                      // Recipe details will be implemented next.
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // Return the appropriate icon for each recipe category.
  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'breakfast':
        return Icons.wb_sunny_outlined;
      case 'lunch':
        return Icons.soup_kitchen_outlined;
      case 'dinner':
        return Icons.nightlight_outlined;
      case 'dessert':
        return Icons.cake_outlined;
      default:
        return Icons.restaurant;
    }
  }
}
