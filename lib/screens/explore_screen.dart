import 'package:flutter/material.dart';
import '../theme/tiabi_theme.dart';
import '../widgets/recipe_card.dart';
import '../widgets/tiabi_drawer.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _selectedCategory = 0;
  final _searchCtrl = TextEditingController();

  static const _categories = [
    ('All', Icons.restaurant),
    ('Breakfast', Icons.wb_sunny_outlined),
    ('Lunch', Icons.soup_kitchen_outlined),
    ('Dinner', Icons.nightlight_outlined),
    ('Dessert', Icons.cake_outlined),
  ];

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
            Align(
              alignment: Alignment.centerLeft,
              child: Builder(
                builder: (ctx) => IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.menu, size: 24, color: TiabiColors.inkText),
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search for a recipe',
                hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13.5),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.tune, color: Color(0xFF374151), size: 20),
                  onPressed: () {},
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: TiabiColors.borderGrey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: TiabiColors.forestGreen, width: 1.4),
                ),
              ),
            ),
            const SizedBox(height: 12),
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
                    onTap: () => setState(() => _selectedCategory = index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: active ? TiabiColors.emeraldGreen : const Color(0xFFF3F4F6),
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
                              color: active ? Colors.white : TiabiColors.inkText,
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
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.56,
              children: [
                RecipeCard(
                  title: 'Chicken Pasta',
                  duration: '30 min',
                  priceDa: '450 DA',
                  category: 'Lunch',
                  categoryIcon: Icons.soup_kitchen_outlined,
                  imageAssetOrUrl: '',
                  onViewDetails: () {},
                ),
                RecipeCard(
                  title: 'Greek Salad',
                  duration: '35 min',
                  priceDa: '300 DA',
                  category: 'Dinner',
                  categoryIcon: Icons.nightlight_outlined,
                  imageAssetOrUrl: '',
                  onViewDetails: () {},
                ),
                RecipeCard(
                  title: 'Pumpkin Soup',
                  duration: '25 min',
                  priceDa: '250 DA',
                  category: 'Dinner',
                  categoryIcon: Icons.nightlight_outlined,
                  imageAssetOrUrl: '',
                  onViewDetails: () {},
                ),
                RecipeCard(
                  title: 'Chocolate Lava Cake',
                  duration: '20 min',
                  priceDa: '400 DA',
                  category: 'Dessert',
                  categoryIcon: Icons.cake_outlined,
                  imageAssetOrUrl: '',
                  onViewDetails: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
