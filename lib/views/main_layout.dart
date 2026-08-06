import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../providers/app_state_providers.dart';
import 'home/home_screen.dart';
import 'category/categories_screen.dart';
import 'cart/cart_screen.dart';
import 'orders/orders_screen.dart';
import 'profile/profile_screen.dart';
import 'widgets/animated_icon_widget.dart';

class MainLayout extends StatefulWidget {
  final int initialIndex;
  const MainLayout({super.key, this.initialIndex = 0});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  final List<Widget> _screens = const [
    HomeScreen(),
    CategoriesScreen(),
    CartScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<AppStateProvider>().cartItems.fold(0, (sum, i) => sum + i.quantity);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: AnimatedIconWidget(type: AnimatedIconType.sparkle, size: 24),
            label: AppStrings.navHome,
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined),
            activeIcon: AnimatedIconWidget(type: AnimatedIconType.category, size: 24),
            label: AppStrings.navCategories,
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount', style: const TextStyle(color: Colors.white, fontSize: 10)),
              backgroundColor: AppColors.secondary,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            activeIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount', style: const TextStyle(color: Colors.white, fontSize: 10)),
              backgroundColor: AppColors.secondary,
              child: const AnimatedIconWidget(type: AnimatedIconType.cart, size: 24),
            ),
            label: AppStrings.navCart,
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: AnimatedIconWidget(type: AnimatedIconType.success, size: 24),
            label: AppStrings.navOrders,
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: AnimatedIconWidget(type: AnimatedIconType.heart, size: 24),
            label: AppStrings.navProfile,
          ),
        ],
      ),
    );
  }
}
