import 'package:flutter/material.dart';
import '../theme/tiabi_theme.dart';
import '../widgets/recipe_card.dart';

class GenerateScreen extends StatelessWidget {
  final VoidCallback? onBack;

  const GenerateScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: TiabiColors.inkText),
          onPressed: onBack ?? () => Navigator.maybePop(context),
        ),
      ),
      body: GridView.count(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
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
        ],
      ),
    );
  }
}
