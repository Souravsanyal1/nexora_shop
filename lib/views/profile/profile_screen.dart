import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/app_state_providers.dart';
import '../orders/orders_screen.dart';
import '../wishlist/wishlist_screen.dart';
import 'address_screen.dart';
import 'profile_settings_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/login_register_screen.dart';

import '../../core/services/media_service.dart';

import '../widgets/animated_icon_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _avatarPath;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.myProfile),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // User Avatar & Name Header
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final path = await MediaService.showImageSourcePicker(context);
                      if (path != null) {
                        setState(() {
                          _avatarPath = path;
                        });
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('প্রোফাইল ছবি সফলভাবে আপডেট করা হয়েছে!')),
                          );
                        }
                      }
                    },
                    child: Stack(
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryLight,
                            border: Border.all(color: AppColors.primary, width: 2),
                          ),
                          child: _avatarPath != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(45),
                                  child: Image.network(
                                    _avatarPath!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 50, color: AppColors.primary),
                                  ),
                                )
                              : const Icon(Icons.person, size: 50, color: AppColors.primary),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    appState.currentUser.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${appState.currentUser.phone} • ${appState.currentUser.email}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Activity Stats Grid
            Row(
              children: [
                _buildStatCard(
                  title: 'অর্ডার',
                  value: '${appState.orders.length}',
                  icon: Icons.shopping_bag_outlined,
                  color: AppColors.primary,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const OrdersScreen()),
                    );
                  },
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  title: 'উইশলিস্ট',
                  value: '${appState.wishlist.length}',
                  icon: Icons.favorite_border,
                  color: AppColors.secondary,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const WishlistScreen()),
                    );
                  },
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  title: 'রিভিউ',
                  value: '১২',
                  icon: Icons.star_border,
                  color: Colors.amber.shade700,
                  onTap: () {},
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Menu Options List
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const AnimatedIconWidget(type: AnimatedIconType.success, size: 24),
                    title: const Text('আমার অর্ডারসমূহ', style: TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const OrdersScreen()),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const AnimatedIconWidget(type: AnimatedIconType.delivery, size: 24),
                    title: const Text(AppStrings.savedAddresses, style: TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AddressScreen()),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const AnimatedIconWidget(type: AnimatedIconType.heart, size: 24),
                    title: const Text(AppStrings.wishlist, style: TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const WishlistScreen()),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const AnimatedIconWidget(type: AnimatedIconType.sparkle, size: 24),
                    title: const Text(
                      AppStrings.adminDashboard,
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.secondary),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.error),
                    title: const Text(
                      AppStrings.logout,
                      style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginRegisterScreen()),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 6),
              Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 2),
              Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
