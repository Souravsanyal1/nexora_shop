import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state_providers.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import 'add_edit_product_dialog.dart';
import '../widgets/media_upload_box.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _productSearchQuery = '';
  String _orderStatusFilter = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings, color: Colors.white),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'নেক্সোরা শপ — অ্যাডমিন ওয়েব কন্ট্রোল',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.campaign, color: AppColors.secondary),
            tooltip: 'পুশ নোটিফিকেশন পাঠান (Push Broadcast)',
            onPressed: () => _showSendNotificationDialog(context, appState),
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.secondary,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard_outlined), text: 'ড্যাশবোর্ড'),
            Tab(icon: Icon(Icons.inventory_2_outlined), text: 'পণ্য ম্যানেজমেন্ট'),
            Tab(icon: Icon(Icons.shopping_cart_outlined), text: 'অর্ডার অনুমোদন'),
            Tab(icon: Icon(Icons.category_outlined), text: 'ক্যাটাগরি কন্ট্রোল'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(appState),
          _buildProductsTab(appState, isDesktop),
          _buildOrdersTab(appState),
          _buildCategoriesTab(appState),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 1: OVERVIEW & STATS
  // ---------------------------------------------------------------------------
  Widget _buildOverviewTab(AppStateProvider appState) {
    final totalRevenue = appState.orders.fold(0.0, (sum, o) => sum + o.totalAmount);
    final pendingOrders = appState.orders.where((o) => o.status == 'Pending').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('লাইভ মেট্রিক্স ও ওভারভিউ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
            shrinkWrap: true,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildMetricCard('মোট বিক্রি (Revenue)', '৳${totalRevenue.toInt()}', Icons.monetization_on, AppColors.success),
              _buildMetricCard('মোট অর্ডার', '${appState.orders.length}', Icons.shopping_bag, AppColors.primary),
              _buildMetricCard('অনুমোদন অপেক্ষমাণ', '$pendingOrders টি', Icons.pending_actions, Colors.orange),
              _buildMetricCard('সক্রিয় পণ্য', '${appState.products.length} টি', Icons.inventory, AppColors.secondary),
            ],
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              const Expanded(
                child: Text('সাম্প্রতিক অর্ডারসমূহ (Real-Time)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _tabController.animateTo(2),
                icon: const Icon(Icons.launch, size: 14),
                label: const Text('সব অর্ডার'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (appState.orders.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Center(child: Text('এখনো কোনো নতুন অর্ডার আসেনি।')),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: appState.orders.length > 5 ? 5 : appState.orders.length,
              itemBuilder: (context, index) {
                final order = appState.orders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(order.status).withValues(alpha: 0.2),
                      child: Icon(Icons.shopping_bag, color: _getStatusColor(order.status)),
                    ),
                    title: Text('${order.orderNumber} - ৳${order.totalAmount.toInt()}'),
                    subtitle: Text('ঠিকানা: ${order.deliveryAddress} | পেমেন্ট: ${order.paymentMethod}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Chip(
                          label: Text(order.status, style: const TextStyle(fontSize: 11, color: Colors.white)),
                          backgroundColor: _getStatusColor(order.status),
                        ),
                        if (order.status == 'Pending') ...[
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.check_circle, color: AppColors.success),
                            tooltip: 'অনুমোদন করুন',
                            onPressed: () {
                              appState.updateOrderStatus(order.id, 'Processing');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('অর্ডার ${order.orderNumber} অনুমোদন করা হয়েছে!')),
                              );
                            },
                          ),
                        ]
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: PRODUCTS CRUD MANAGEMENT
  // ---------------------------------------------------------------------------
  Widget _buildProductsTab(AppStateProvider appState, bool isDesktop) {
    final filtered = appState.products.where((p) {
      return p.title.toLowerCase().contains(_productSearchQuery.toLowerCase()) ||
          p.category.toLowerCase().contains(_productSearchQuery.toLowerCase());
    }).toList();

    final catNames = appState.categories.map((c) => c.name).toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Action Header Bar
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'পণ্য বা ক্যাটাগরি সার্চ করুন...',
                    prefixIcon: Icon(Icons.search),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onChanged: (v) => setState(() => _productSearchQuery = v),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                icon: const Icon(Icons.add),
                label: const Text('নতুন পণ্য পোস্ট করুন'),
                onPressed: () async {
                  final newProd = await showDialog<ProductModel>(
                    context: context,
                    builder: (_) => AddEditProductDialog(categories: catNames),
                  );
                  if (newProd != null) {
                    await appState.addProduct(newProd);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('নতুন পণ্য সফলভাবে পোস্ট করা হয়েছে!')),
                      );
                    }
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Product Table / List
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('কোনো পণ্য পাওয়া যায়নি।'))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final product = filtered[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              product.images.isNotEmpty ? product.images.first : '',
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.image),
                            ),
                          ),
                          title: Text(product.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text('৳${product.price.toInt()} | ক্যাটাগরি: ${product.category} | স্টক: ${product.stock} টি'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: AppColors.primary),
                                tooltip: 'এডিট করুন',
                                onPressed: () async {
                                  final updatedProd = await showDialog<ProductModel>(
                                    context: context,
                                    builder: (_) => AddEditProductDialog(
                                      product: product,
                                      categories: catNames,
                                    ),
                                  );
                                  if (updatedProd != null) {
                                    await appState.updateProduct(updatedProd);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('পণ্য আপডেট করা হয়েছে!')),
                                      );
                                    }
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                tooltip: 'ডিলিট করুন',
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('পণ্য মুছে ফেলুন'),
                                      content: Text('আপনি কি সত্যিই "${product.title}" পণ্যটি মুছে ফেলতে চান?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('না')),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                          onPressed: () => Navigator.pop(context, true),
                                          child: const Text('হ্যাঁ, মুছে ফেলুন'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    await appState.deleteProduct(product.id);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('পণ্যটি সফলভাবে মুছে ফেলা হয়েছে!')),
                                      );
                                    }
                                  }
                                },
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
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 3: ORDERS CONTROL & APPROVAL
  // ---------------------------------------------------------------------------
  Widget _buildOrdersTab(AppStateProvider appState) {
    final filteredOrders = appState.orders.where((o) {
      if (_orderStatusFilter == 'All') return true;
      return o.status == _orderStatusFilter;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Filter Wrap
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              const Text('স্ট্যাটাস ফিল্টার: ', style: TextStyle(fontWeight: FontWeight.bold)),
              ...['All', 'Pending', 'Processing', 'Shipped', 'Delivered'].map((status) {
                final isSelected = _orderStatusFilter == status;
                return ChoiceChip(
                  label: Text(status),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) setState(() => _orderStatusFilter = status);
                  },
                );
              }),
            ],
          ),
          const SizedBox(height: 16),

          Expanded(
            child: filteredOrders.isEmpty
                ? const Center(child: Text('কোনো অর্ডার পাওয়া যায়নি।'))
                : ListView.builder(
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ExpansionTile(
                          leading: CircleAvatar(
                            backgroundColor: _getStatusColor(order.status).withValues(alpha: 0.2),
                            child: Icon(Icons.receipt_long, color: _getStatusColor(order.status)),
                          ),
                          title: Text('অর্ডার: ${order.orderNumber} (৳${order.totalAmount.toInt()})'),
                          subtitle: Text('গ্রাহক ঠিকানা: ${order.deliveryAddress} | পেমেন্ট: ${order.paymentMethod}'),
                          trailing: DropdownButton<String>(
                            value: ['Pending', 'Processing', 'Shipped', 'Delivered'].contains(order.status)
                                ? order.status
                                : 'Pending',
                            items: ['Pending', 'Processing', 'Shipped', 'Delivered'].map((s) {
                              return DropdownMenuItem(value: s, child: Text(s));
                            }).toList(),
                            onChanged: (newStatus) {
                              if (newStatus != null) {
                                appState.updateOrderStatus(order.id, newStatus);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('অর্ডার স্ট্যাটাস "$newStatus" আপডেট করা হয়েছে!')),
                                );
                              }
                            },
                          ),
                          children: [
                            const Divider(),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('অর্ডারের পণ্যসমূহ:', style: TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 6),
                                  ...order.items.map(
                                    (item) => Padding(
                                      padding: const EdgeInsets.only(bottom: 4.0),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.check, size: 18, color: AppColors.primary),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text('${item.product.title} (x${item.quantity}) - ৳${item.totalPrice.toInt()}'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 4: CATEGORIES CONTROL
  // ---------------------------------------------------------------------------
  Widget _buildCategoriesTab(AppStateProvider appState) {
    final catNameController = TextEditingController();
    final catImageController = TextEditingController();
    final subCatsController = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('ক্যাটাগরি ও মডিউল সেটিংস', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('নতুন ক্যাটাগরি'),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('নতুন ক্যাটাগরি তৈরি করুন'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: catNameController,
                            decoration: const InputDecoration(labelText: 'ক্যাটাগরির নাম'),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: catImageController,
                            decoration: const InputDecoration(labelText: 'ছবি URL'),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: subCatsController,
                            decoration: const InputDecoration(labelText: 'সাব-ক্যাটাগরি (Comma separated)'),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('বাতিল')),
                        ElevatedButton(
                          onPressed: () {
                            if (catNameController.text.isNotEmpty) {
                              final subs = subCatsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
                              final newCat = CategoryModel(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                name: catNameController.text.trim(),
                                imageUrl: catImageController.text.trim().isNotEmpty
                                    ? catImageController.text.trim()
                                    : 'https://images.unsplash.com/photo-1498049860654-af1a5c566876?w=300',
                                icon: Icons.category,
                                subCategories: subs.isNotEmpty ? subs : ['সাধারণ'],
                              );
                              appState.addCategory(newCat);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('ক্যাটাগরি যোগ করা হয়েছে!')),
                              );
                            }
                          },
                          child: const Text('সংরক্ষণ করুন'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          Expanded(
            child: GridView.builder(
              itemCount: appState.categories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.2,
              ),
              itemBuilder: (context, index) {
                final cat = appState.categories[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Icon(cat.icon, size: 36, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 4),
                              Text('${cat.subCategories.length} টি সাব-ক্যাটাগরি', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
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
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Processing':
        return Colors.orange;
      case 'Shipped':
        return Colors.blue;
      case 'Delivered':
        return AppColors.success;
      default:
        return AppColors.primary;
    }
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  void _showSendNotificationDialog(BuildContext context, AppStateProvider appState) {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final imageController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.campaign, color: AppColors.primary),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'পুশ নোটিফিকেশন পাঠান',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'নোটিফিকেশনের শিরোনাম *',
                    hintText: 'উদা: ৫০% ছাড়ের মেগা ডিল! 🔥',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bodyController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'বার্তা/বিস্তারিত বিবরণ *',
                    hintText: 'উদা: পছন্দের জামা বা গ্যাজেট অর্ডার করুন এখনই...',
                  ),
                ),
                const SizedBox(height: 12),
                StatefulBuilder(
                  builder: (ctx, setDialogState) {
                    return MediaUploadBox(
                      title: 'নোটিফিকেশন ব্যানার/ছবি আপলোড (Optional)',
                      hintText: 'Drag and Drop promo image or tap to Browse',
                      currentMediaUrl: imageController.text.isNotEmpty ? imageController.text : null,
                      onMediaSelected: (path) {
                        setDialogState(() {
                          imageController.text = path;
                        });
                      },
                      onMediaRemoved: () {
                        setDialogState(() {
                          imageController.text = '';
                        });
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('বাতিল')),
          ElevatedButton.icon(
            icon: const Icon(Icons.send, size: 16),
            label: const Text('সব ইউজারকে পাঠান'),
            onPressed: () async {
              if (titleController.text.trim().isNotEmpty && bodyController.text.trim().isNotEmpty) {
                await appState.sendPushNotification(
                  title: titleController.text.trim(),
                  body: bodyController.text.trim(),
                  imageUrl: imageController.text.trim().isNotEmpty ? imageController.text.trim() : null,
                );
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('পুশ নোটিফিকেশন সকল ইউজারের কাছে ব্রডকাস্ট করা হয়েছে! 🚀')),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
