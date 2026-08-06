import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state_providers.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('নেক্সোরা শপ — অ্যাডমিন প্যানেল'),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.notifications_active_outlined), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('লাইভ ওভারভিউ ও স্ট্যাটস', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // Metrics Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildMetricCard('আজকের বিক্রি', '৳৫৮,৪৫০', Icons.monetization_on, AppColors.success),
                _buildMetricCard('মোট অর্ডার', '${appState.orders.length + 14}', Icons.shopping_bag, AppColors.primary),
                _buildMetricCard('মোট গ্রাহক', '১,২৪০ জন', Icons.people, AppColors.secondary),
                _buildMetricCard('লো স্টক অ্যালার্ট', '৩ টি পণ্য', Icons.warning_amber_rounded, AppColors.error),
              ],
            ),

            const SizedBox(height: 24),

            const Text('দ্রুত নেভিগেশন মডিউল', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.inventory_2_outlined, color: AppColors.primary),
                    title: const Text('পণ্য ম্যানেজমেন্ট (Product Catalog)'),
                    subtitle: Text('${appState.products.length} টি সক্রিয় পণ্য রয়েছে'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.receipt_long_outlined, color: AppColors.secondary),
                    title: const Text('অর্ডার ম্যানেজমেন্ট & স্ট্যাটাস আপডেট'),
                    subtitle: Text('${appState.orders.length} টি নতুন অর্ডার জমা পড়েছে'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.category_outlined, color: Colors.purple),
                    title: const Text('ক্যাটাগরি ও ব্যানার সেটিংস'),
                    subtitle: const Text('হোমপেজ ব্যানার ও ক্যারোসেল কনফিগারেশন'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.analytics_outlined, color: Colors.teal),
                    title: const Text('সেলস রিপোর্ট ও ইনভয়েস জেনারেটর'),
                    subtitle: const Text('দৈনিক ও মাসিক পিডিএফ রিপোর্ট'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text('সাম্প্রতিক অর্ডারসমূহ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: appState.orders.length,
              itemBuilder: (context, index) {
                final order = appState.orders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text('${order.orderNumber} - ${order.deliveryAddress.split(',').first}'),
                    subtitle: Text('পেমেন্ট: ${order.paymentMethod}'),
                    trailing: Text('৳${order.totalAmount.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              Icon(icon, color: color, size: 20),
            ],
          ),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
