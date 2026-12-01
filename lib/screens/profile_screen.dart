import 'package:flutter/material.dart';
import '../theme/tiabi_theme.dart';
import '../widgets/add_dish_sheet.dart';
import '../widgets/recipe_card.dart';
import '../widgets/tiabi_drawer.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const TiabiDrawer(),
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (_, __) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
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
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 92,
                            height: 92,
                            color: const Color(0xFFE5E7EB),
                            child: const Icon(Icons.person, size: 42, color: TiabiColors.mutedText),
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Chef Sarah',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: TiabiColors.inkText,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(Icons.verified, size: 17, color: TiabiColors.forestGreen),
                                ],
                              ),
                              SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.phone, size: 14, color: TiabiColors.mutedText),
                                  SizedBox(width: 5),
                                  Text(
                                    '06 66 66 66 66',
                                    style: TextStyle(fontSize: 13, color: TiabiColors.mutedText),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TabBar(
                      controller: _tabController,
                      indicatorColor: TiabiColors.forestGreen,
                      indicatorWeight: 2.5,
                      labelColor: TiabiColors.forestGreen,
                      unselectedLabelColor: const Color(0xFF374151),
                      labelStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      tabs: const [
                        Tab(text: 'My Dishes'),
                        Tab(text: 'My Recipies'),
                        Tab(text: 'My Requests'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            controller: _tabController,
            children: [
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const AddDishSheet(),
                      ),
                      icon: const Icon(Icons.add_circle, size: 28, color: TiabiColors.forestGreen),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: TiabiColors.borderGrey),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CHICKEN PASTA',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: TiabiColors.inkText),
                        ),
                        SizedBox(height: 4),
                        SizedBox(width: 48, child: Divider(height: 1, thickness: 2, color: TiabiColors.forestGreen)),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.access_time, size: 14, color: TiabiColors.mutedText),
                            SizedBox(width: 4),
                            Text('30 min', style: TextStyle(fontSize: 12, color: Color(0xFF4B5563))),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text('|', style: TextStyle(color: TiabiColors.borderGrey)),
                            ),
                            Icon(Icons.shopping_bag_outlined, size: 14, color: TiabiColors.mutedText),
                            SizedBox(width: 4),
                            Text('450 DA', style: TextStyle(fontSize: 12, color: Color(0xFF4B5563))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              GridView.count(
                padding: const EdgeInsets.all(16),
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
                    priceDa: '350 DA',
                    category: 'Dinner',
                    categoryIcon: Icons.nightlight_outlined,
                    imageAssetOrUrl: '',
                    onViewDetails: () {},
                  ),
                  RecipeCard(
                    title: 'Chocolate Lava Cake',
                    duration: '20 min',
                    priceDa: '500 DA',
                    category: 'Dessert',
                    categoryIcon: Icons.cake_outlined,
                    imageAssetOrUrl: '',
                    onViewDetails: () {},
                  ),
                ],
              ),
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 78,
                          height: 86,
                          decoration: BoxDecoration(
                            color: TiabiColors.softMint,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF9BB8A4)),
                          ),
                          child: const Icon(Icons.person_outline, size: 36, color: TiabiColors.forestGreen),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Razane Menaa',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: TiabiColors.inkText),
                              ),
                              const SizedBox(height: 2),
                              const Text('06 66 66 66 66', style: TextStyle(fontSize: 11, color: TiabiColors.mutedText)),
                              const Text('Couscous', style: TextStyle(fontSize: 11, color: TiabiColors.mutedText)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 30,
                                      child: OutlinedButton(
                                        onPressed: () {},
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: TiabiColors.inkText,
                                          side: const BorderSide(color: TiabiColors.forestGreen),
                                          padding: EdgeInsets.zero,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                        ),
                                        child: const Text('Reject', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: SizedBox(
                                      height: 30,
                                      child: ElevatedButton(
                                        onPressed: () {},
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: TiabiColors.forestGreen,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          padding: EdgeInsets.zero,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                        ),
                                        child: const Text('Approve', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
