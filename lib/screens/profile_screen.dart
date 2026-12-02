import 'package:flutter/material.dart';

import '../theme/tiabi_theme.dart';
import '../services/api_service.dart';
import '../widgets/add_dish_sheet.dart';
import '../widgets/recipe_card.dart';
import '../widgets/tiabi_drawer.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  List<Map<String, dynamic>> _dishes = [];
  List<Map<String, dynamic>> _recipes = [];
  List<Map<String, dynamic>> _orders = [];

  bool _loadingDishes = true;
  bool _loadingRecipes = true;
  bool _loadingOrders = true;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);

    _loadDishes();
    _loadRecipes();
    _loadOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Load chef's dishes.
  Future<void> _loadDishes() async {
    try {
      final result = await ApiService.getMyDishes();

      if (!mounted) return;

      setState(() {
        _dishes = result;
        _loadingDishes = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loadingDishes = false);
      _showMessage('Failed to load dishes: $e');
    }
  }

  // Load chef's recipes.
  Future<void> _loadRecipes() async {
    try {
      final result = await ApiService.getMyRecipes();

      if (!mounted) return;

      setState(() {
        _recipes = result;
        _loadingRecipes = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loadingRecipes = false);
      _showMessage('Failed to load recipes: $e');
    }
  }

  // Load incoming customer orders.
  Future<void> _loadOrders() async {
    try {
      final result = await ApiService.getChefOrders();

      if (!mounted) return;

      setState(() {
        _orders = result;
        _loadingOrders = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loadingOrders = false);
      _showMessage('Failed to load requests: $e');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Open AddDishSheet and save the returned dish.
  Future<void> _addDish() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddDishSheet(),
    );

    if (result == null) return;

    try {
      final newDish = await ApiService.createDish(
        dishname: result['name'],
        duration: result['duration'],
        budget: result['budget'],
      );

      if (!mounted) return;

      setState(() {
        _dishes.insert(0, newDish);
      });

      _showMessage('Dish added successfully!');
    } catch (e) {
      _showMessage('Failed to add dish: $e');
    }
  }

  // Accept or reject an order.
  Future<void> _changeOrderStatus(
    Map<String, dynamic> order,
    String status,
  ) async {
    try {
      final orderId = order['order_id'];

      await ApiService.updateOrderStatus(orderId: orderId, status: status);

      if (!mounted) return;

      await _loadOrders();

      _showMessage(
        status == 'accepted'
            ? 'Order accepted successfully!'
            : 'Order rejected successfully!',
      );
    } catch (e) {
      _showMessage('Failed to update order: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final username = ApiService.currentUser?['username'] ?? 'Chef';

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
                        icon: const Icon(
                          Icons.menu,
                          size: 24,
                          color: TiabiColors.inkText,
                        ),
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
                            child: const Icon(
                              Icons.person,
                              size: 42,
                              color: TiabiColors.mutedText,
                            ),
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      username,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: TiabiColors.inkText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.verified,
                                    size: 17,
                                    color: TiabiColors.forestGreen,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.phone,
                                    size: 14,
                                    color: TiabiColors.mutedText,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    ApiService.currentUser?['phone_number']
                                            ?.toString() ??
                                        'Phone not available',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: TiabiColors.mutedText,
                                    ),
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
                      labelStyle: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                      tabs: const [
                        Tab(text: 'My Dishes'),
                        Tab(text: 'My Recipes'),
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
              _buildDishesTab(),
              _buildRecipesTab(),
              _buildRequestsTab(),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 1: MY DISHES
  Widget _buildDishesTab() {
    if (_loadingDishes) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadDishes,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: _addDish,
              icon: const Icon(
                Icons.add_circle,
                size: 28,
                color: TiabiColors.forestGreen,
              ),
            ),
          ),

          if (_dishes.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 50),
              child: Center(
                child: Text(
                  'You have not added any dishes yet.',
                  style: TextStyle(color: TiabiColors.mutedText),
                ),
              ),
            ),

          ..._dishes.map((dish) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: TiabiColors.borderGrey),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (dish['dishname'] ?? 'Unnamed dish')
                        .toString()
                        .toUpperCase(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: TiabiColors.inkText,
                    ),
                  ),

                  const SizedBox(
                    width: 48,
                    child: Divider(
                      height: 1,
                      thickness: 2,
                      color: TiabiColors.forestGreen,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 14,
                        color: TiabiColors.mutedText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${dish['duration']} min',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF4B5563),
                        ),
                      ),

                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          '|',
                          style: TextStyle(color: TiabiColors.borderGrey),
                        ),
                      ),

                      const Icon(
                        Icons.shopping_bag_outlined,
                        size: 14,
                        color: TiabiColors.mutedText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${dish['budget']} DA',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // TAB 2: MY RECIPES
  Widget _buildRecipesTab() {
    if (_loadingRecipes) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_recipes.isEmpty) {
      return const Center(
        child: Text(
          'You have not shared any recipes yet.',
          style: TextStyle(color: TiabiColors.mutedText),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRecipes,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _recipes.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.56,
        ),
        itemBuilder: (context, index) {
          final recipe = _recipes[index];

          final category = (recipe['category'] ?? 'lunch').toString();

          IconData categoryIcon;

          switch (category.toLowerCase()) {
            case 'breakfast':
              categoryIcon = Icons.free_breakfast_outlined;
              break;
            case 'dinner':
              categoryIcon = Icons.nightlight_outlined;
              break;
            case 'dessert':
              categoryIcon = Icons.cake_outlined;
              break;
            default:
              categoryIcon = Icons.soup_kitchen_outlined;
          }

          return RecipeCard(
            title: recipe['recipename']?.toString() ?? 'Recipe',
            duration: '${recipe['duration'] ?? 0} min',
            priceDa: '${recipe['budget'] ?? 0} DA',
            category: category[0].toUpperCase() + category.substring(1),
            categoryIcon: categoryIcon,
            imageAssetOrUrl: recipe['photo']?.toString() ?? '',
            onViewDetails: () {
              // Recipe details can be connected here later.
            },
          );
        },
      ),
    );
  }

  // TAB 3: MY REQUESTS
  Widget _buildRequestsTab() {
    if (_loadingOrders) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_orders.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 50),
              child: Center(
                child: Text(
                  'You have no customer requests yet.',
                  style: TextStyle(color: TiabiColors.mutedText),
                ),
              ),
            ),

          ..._orders.map((order) {
            final customer = order['customer'] as Map<String, dynamic>? ?? {};

            final dish = order['dish'] as Map<String, dynamic>? ?? {};

            final status = order['status']?.toString() ?? 'pending';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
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
                    child: const Icon(
                      Icons.person_outline,
                      size: 36,
                      color: TiabiColors.forestGreen,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer['username']?.toString() ?? 'Customer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: TiabiColors.inkText,
                          ),
                        ),

                        const SizedBox(height: 2),

                        Text(
                          customer['phone_number']?.toString() ??
                              'Phone not available',
                          style: const TextStyle(
                            fontSize: 11,
                            color: TiabiColors.mutedText,
                          ),
                        ),

                        Text(
                          dish['dishname']?.toString() ?? 'Dish unavailable',
                          style: const TextStyle(
                            fontSize: 11,
                            color: TiabiColors.mutedText,
                          ),
                        ),

                        const SizedBox(height: 6),

                        if (status == 'pending')
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 30,
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        _changeOrderStatus(order, 'rejected'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: TiabiColors.inkText,
                                      side: const BorderSide(
                                        color: TiabiColors.forestGreen,
                                      ),
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                    child: const Text(
                                      'Reject',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              Expanded(
                                child: SizedBox(
                                  height: 30,
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        _changeOrderStatus(order, 'accepted'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: TiabiColors.forestGreen,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                    child: const Text(
                                      'Approve',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            'Status: ${status.toUpperCase()}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: status == 'accepted'
                                  ? TiabiColors.forestGreen
                                  : Colors.red,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
