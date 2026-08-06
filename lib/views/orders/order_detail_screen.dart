import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/order_model.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('অর্ডার ডিটেইল: ${order.orderNumber}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tracking Header Card
            Card(
              color: AppColors.primaryLight,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.local_shipping_outlined, color: AppColors.primary, size: 36),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ট্র্যাকিং আইডি: ${order.trackingId}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 4),
                        const Text('অনুমানিক ডেলিভারি সময়: ২-৩ দিন', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Order Status Timeline
            const Text('অর্ডার স্ট্যাটাস টাইমলাইন', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: order.statusHistory.asMap().entries.map((entry) {
                    final index = entry.key;
                    final step = entry.value;
                    final isLast = index == order.statusHistory.length - 1;

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: step.isCompleted ? AppColors.success : Colors.grey.shade300,
                                shape: BoxShape.circle,
                              ),
                              child: step.isCompleted
                                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                                  : null,
                            ),
                            if (!isLast)
                              Container(
                                width: 2,
                                height: 40,
                                color: step.isCompleted ? AppColors.success : Colors.grey.shade300,
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(step.status, style: TextStyle(fontWeight: FontWeight.bold, color: step.isCompleted ? AppColors.textPrimary : AppColors.textHint)),
                              const SizedBox(height: 2),
                              Text(step.description, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Items List
            const Text('অর্ডার আইটেম', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),

            Card(
              child: Column(
                children: order.items.map((item) {
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(item.product.images.first),
                    ),
                    title: Text(item.product.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('পরিমাণ: ${item.quantity}'),
                    trailing: Text('৳${item.totalPrice.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // Delivery Address Card
            const Text('ডেলিভারি ঠিকানা', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on_outlined, color: AppColors.primary),
                title: Text(order.deliveryAddress),
                subtitle: Text('পেমেন্ট: ${order.paymentMethod}'),
              ),
            ),

            const SizedBox(height: 24),

            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('ইনভয়েস পিডিএফ জেনারেট হচ্ছে...')),
                );
              },
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('ইনভয়েস পিডিএফ ডাউনলোড করুন'),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
