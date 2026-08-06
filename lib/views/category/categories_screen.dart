import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/app_state_providers.dart';
import '../search/search_screen.dart';
import '../widgets/animated_icon_widget.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  int _selectedCategoryIndex = 0;

  IconData _getSubcategoryIcon(String sub) {
    final lower = sub.toLowerCase();
    if (lower.contains('হেডফোন') || lower.contains('headphone')) {
      return Icons.headphones_rounded;
    } else if (lower.contains('স্মার্টফোন') || lower.contains('ফোন') || lower.contains('phone')) {
      return Icons.smartphone_rounded;
    } else if (lower.contains('ল্যাপটপ') || lower.contains('laptop')) {
      return Icons.laptop_mac_rounded;
    } else if (lower.contains('ওয়াচ') || lower.contains('watch')) {
      return Icons.watch_rounded;
    } else if (lower.contains('ক্যামেরা') || lower.contains('camera')) {
      return Icons.camera_alt_rounded;
    } else if (lower.contains('শার্ট') || lower.contains('shirt')) {
      return Icons.checkroom_rounded;
    } else if (lower.contains('প্যান্ট') || lower.contains('pant')) {
      return Icons.dry_cleaning_rounded;
    } else if (lower.contains('শাড়ি') || lower.contains('saree')) {
      return Icons.strikethrough_s_rounded;
    } else if (lower.contains('জুতো') || lower.contains('shoes')) {
      return Icons.roller_skating_rounded;
    } else if (lower.contains('ফ্রিজ') || lower.contains('রেফ্রিজারেটর') || lower.contains('fridge')) {
      return Icons.kitchen_rounded;
    } else if (lower.contains('এসি') || lower.contains('ac')) {
      return Icons.ac_unit_rounded;
    } else if (lower.contains('ওভেন') || lower.contains('মাইক্রোওয়েভ')) {
      return Icons.microwave_rounded;
    } else if (lower.contains('টিভি') || lower.contains('tv')) {
      return Icons.tv_rounded;
    } else if (lower.contains('চাল') || lower.contains('ডাল') || lower.contains('rice')) {
      return Icons.rice_bowl_rounded;
    } else if (lower.contains('পানীয়') || lower.contains('drink')) {
      return Icons.local_drink_rounded;
    } else if (lower.contains('ফল') || lower.contains('fruit')) {
      return Icons.apple_rounded;
    } else if (lower.contains('স্কিন') || lower.contains('skin')) {
      return Icons.face_retouching_natural_rounded;
    } else if (lower.contains('মেকআপ') || lower.contains('makeup')) {
      return Icons.brush_rounded;
    } else if (lower.contains('ফিটনেস') || lower.contains('জিমে') || lower.contains('gym')) {
      return Icons.fitness_center_rounded;
    }
    return Icons.category_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final categories = appState.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.categoriesTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
          ),
        ],
      ),
      body: categories.isEmpty
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Builder(
              builder: (context) {
                final safeIndex = _selectedCategoryIndex < categories.length ? _selectedCategoryIndex : 0;
                final activeCategory = categories[safeIndex];

                return Row(
                  children: [
                    // Sidebar categories
                    Container(
                      width: 110,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF141720)
                          : const Color(0xFFF4F6F9),
                      child: ListView.builder(
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          final isSelected = safeIndex == index;

                          return GestureDetector(
                            onTap: () => setState(() => _selectedCategoryIndex = index),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context).scaffoldBackgroundColor
                                    : Colors.transparent,
                                border: Border(
                                  left: BorderSide(
                                    color: isSelected ? AppColors.primary : Colors.transparent,
                                    width: 4,
                                  ),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    cat.icon,
                                    color: isSelected ? AppColors.primary : Colors.grey,
                                    size: 24,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    cat.name,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.primary
                                          : Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Main category detail & sub-categories
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activeCategory.name,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).textTheme.titleLarge?.color,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: GridView.builder(
                                itemCount: activeCategory.subCategories.length,
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 1.0,
                                ),
                                itemBuilder: (context, index) {
                                  final sub = activeCategory.subCategories[index];
                                  final subIcon = _getSubcategoryIcon(sub);

                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(builder: (_) => SearchScreen(initialQuery: sub)),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).cardColor,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.06),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: AppColors.primary.withValues(alpha: 0.12),
                                              shape: BoxShape.circle,
                                            ),
                                            child: subIcon == Icons.headphones_rounded
                                                ? const AnimatedIconWidget(type: AnimatedIconType.sparkle, size: 28)
                                                : Icon(subIcon, color: AppColors.primary, size: 28),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            sub,
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context).textTheme.bodyLarge?.color,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
