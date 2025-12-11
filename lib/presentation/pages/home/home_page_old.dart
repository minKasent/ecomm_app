import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/product_entity.dart';
import '../../../domain/entities/category_entity.dart';
import '../../widgets/product_card.dart';
import '../../widgets/category_chip.dart';
import '../../bloc/product/product_bloc.dart';
import '../../bloc/product/product_event.dart';
import '../../bloc/product/product_state.dart';
import '../cart/cart_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    // Load products and categories when page loads
    context.read<ProductBloc>().add(const LoadProducts());
    context.read<ProductBloc>().add(const LoadCategories());
  }

  // Mock categories
  final List<CategoryEntity> categories = [
    const CategoryEntity(id: '1', name: 'Fruits', icon: '🍎', order: 1),
    const CategoryEntity(id: '2', name: 'Vegetables', icon: '🥬', order: 2),
    const CategoryEntity(id: '3', name: 'Dairy', icon: '🥛', order: 3),
    const CategoryEntity(id: '4', name: 'Bakery', icon: '🍞', order: 4),
    const CategoryEntity(id: '5', name: 'Meat', icon: '🥩', order: 5),
  ];

  // Mock products
  final List<ProductEntity> products = [
    ProductEntity(
      id: '1',
      name: 'Organic Apples',
      description: 'Fresh organic apples from local farms',
      price: 4.99,
      discountPrice: 3.99,
      categoryId: '1',
      storeId: '1',
      imageUrl:
          'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=400',
      unit: 'kg',
      stock: 50,
      rating: 4.8,
      reviewCount: 124,
      createdAt: DateTime.now(),
    ),
    ProductEntity(
      id: '2',
      name: 'Fresh Spinach',
      description: 'Organic fresh spinach leaves',
      price: 2.49,
      categoryId: '2',
      storeId: '1',
      imageUrl:
          'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=400',
      unit: 'bunch',
      stock: 30,
      rating: 4.5,
      reviewCount: 89,
      createdAt: DateTime.now(),
    ),
    ProductEntity(
      id: '3',
      name: 'Whole Milk',
      description: 'Fresh whole milk, pasteurized',
      price: 3.99,
      discountPrice: 2.99,
      categoryId: '3',
      storeId: '1',
      imageUrl:
          'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400',
      unit: 'liter',
      stock: 100,
      rating: 4.9,
      reviewCount: 234,
      createdAt: DateTime.now(),
    ),
    ProductEntity(
      id: '4',
      name: 'Sourdough Bread',
      description: 'Artisan sourdough bread',
      price: 5.99,
      categoryId: '4',
      storeId: '1',
      imageUrl:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400',
      unit: 'loaf',
      stock: 20,
      rating: 4.7,
      reviewCount: 156,
      createdAt: DateTime.now(),
    ),
    ProductEntity(
      id: '5',
      name: 'Organic Bananas',
      description: 'Sweet organic bananas',
      price: 2.99,
      categoryId: '1',
      storeId: '1',
      imageUrl:
          'https://images.unsplash.com/photo-1603833665858-e61d17a86224?w=400',
      unit: 'kg',
      stock: 80,
      rating: 4.6,
      reviewCount: 98,
      createdAt: DateTime.now(),
    ),
    ProductEntity(
      id: '6',
      name: 'Greek Yogurt',
      description: 'Creamy Greek yogurt',
      price: 4.49,
      discountPrice: 3.49,
      categoryId: '3',
      storeId: '1',
      imageUrl:
          'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=400',
      unit: '500g',
      stock: 45,
      rating: 4.8,
      reviewCount: 178,
      createdAt: DateTime.now(),
    ),
  ];

  List<ProductEntity> get filteredProducts {
    if (_selectedCategory == null) return products;
    return products.where((p) => p.categoryId == _selectedCategory).toList();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 1:
        // Categories - already on home
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CartPage()),
        );
        break;
      case 3:
        Navigator.pushNamed(context, '/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              floating: true,
              backgroundColor: AppColors.background,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GroceryMart',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    'Fresh groceries delivered',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              actions: [
                IconButton(icon: const Icon(Icons.search), onPressed: () {}),
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {},
                ),
              ],
            ),

            // Categories
            SliverToBoxAdapter(
              child: Container(
                height: 60,
                margin: const EdgeInsets.symmetric(vertical: 16),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return CategoryChip(
                      category: category,
                      isSelected: _selectedCategory == category.id,
                      onTap: () {
                        setState(() {
                          _selectedCategory = _selectedCategory == category.id
                              ? null
                              : category.id;
                        });
                      },
                    );
                  },
                ),
              ),
            ),

            // Featured Banner
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlack,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fresh Deals',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(color: AppColors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Up to 30% off on selected items',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.white.withValues(alpha: 0.8),
                                ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.local_offer,
                      size: 48,
                      color: AppColors.accentGold,
                    ),
                  ],
                ),
              ),
            ),

            // Section Title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: Text(
                  _selectedCategory == null
                      ? 'All Products'
                      : 'Filtered Products',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),

            // Products Grid
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.7,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  return ProductCard(product: filteredProducts[index]);
                }, childCount: filteredProducts.length),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined),
            activeIcon: Icon(Icons.grid_view),
            label: 'Categories',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
