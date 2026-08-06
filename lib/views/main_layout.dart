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
import '../core/services/native_permission_service.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NativePermissionService.requestAppPermissions();
    });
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
            icon: AnimatedIconWidget(type: AnimatedIconType.sparkle, size: 22, color: Colors.grey),
            activeIcon: AnimatedIconWidget(type: AnimatedIconType.sparkle, size: 26),
            label: AppStrings.navHome,
          ),
          const BottomNavigationBarItem(
            icon: AnimatedIconWidget(type: AnimatedIconType.category, size: 22, color: Colors.grey),
            activeIcon: AnimatedIconWidget(type: AnimatedIconType.category, size: 26),
            label: AppStrings.navCategories,
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount', style: const TextStyle(color: Colors.white, fontSize: 10)),
              backgroundColor: AppColors.secondary,
              child: const AnimatedIconWidget(type: AnimatedIconType.cart, size: 22, color: Colors.grey),
            ),
            activeIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount', style: const TextStyle(color: Colors.white, fontSize: 10)),
              backgroundColor: AppColors.secondary,
              child: const AnimatedIconWidget(type: AnimatedIconType.cart, size: 26),
            ),
            label: AppStrings.navCart,
          ),
          const BottomNavigationBarItem(
            icon: AnimatedIconWidget(type: AnimatedIconType.success, size: 22, color: Colors.grey),
            activeIcon: AnimatedIconWidget(type: AnimatedIconType.success, size: 26),
            label: AppStrings.navOrders,
          ),
          const BottomNavigationBarItem(
            icon: AnimatedIconWidget(type: AnimatedIconType.heart, size: 22, color: Colors.grey),
            activeIcon: AnimatedIconWidget(type: AnimatedIconType.heart, size: 26),
            label: AppStrings.navProfile,
          ),
        ],
      ),
    );
  }
}
