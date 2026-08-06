import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/app_state_providers.dart';
import 'order_success_screen.dart';
import '../widgets/location_picker_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedPayment = AppStrings.bKash;
  String _selectedAddress = 'বাড়ী-৪৪, রোড-১০, সেকশন-০৬, মিরপুর, ঢাকা-১২১৬';

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final cartItems = appState.cartItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.checkoutTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Delivery Address Card
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  AppStrings.deliveryAddress,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () async {
                        final result = await Navigator.of(context).push<Map<String, dynamic>>(
                          MaterialPageRoute(builder: (_) => const LocationPickerScreen()),
                        );
                        if (result != null && result['address'] != null) {
                          setState(() {
                            _selectedAddress = result['address'] as String;
                          });
                          appState.updateUserLocation(result['address'] as String);
                        }
                      },
                      icon: const Icon(Icons.map_rounded, size: 16, color: AppColors.primary),
                      label: const Text('ম্যাপ 🗺️', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('লাইভ জিপিএস অবস্থান নির্ণয় করা হচ্ছে... 📍')),
                        );
                        await appState.fetchAndUpdateUserLocation();
                        setState(() {
                          _selectedAddress = appState.userLocation;
                        });
                      },
                      icon: appState.isFetchingLocation
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                            )
                          : const Icon(Icons.my_location_rounded, size: 16, color: AppColors.primary),
                      label: const Text('জিপিএস 📍', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.location_on, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${appState.currentUser.name} (বাসা)',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _selectedAddress,
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.75),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'ফোন: ${appState.currentUser.phone}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Payment Methods Selection
            const Text(
              AppStrings.paymentMethod,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _buildPaymentOption(
              title: AppStrings.bKash,
              subtitle: 'ইনস্ট্যান্ট পেমেন্ট ও ১০% ক্যাশব্যাক অফার',
              iconColor: AppColors.bKashPink,
              icon: Icons.account_balance_wallet,
              value: AppStrings.bKash,
            ),
            _buildPaymentOption(
              title: AppStrings.nagad,
              subtitle: 'সহজ ও দ্রুত পেমেন্ট সুবিধা',
              iconColor: AppColors.nagadOrange,
              icon: Icons.account_balance_wallet_outlined,
              value: AppStrings.nagad,
            ),
            _buildPaymentOption(
              title: AppStrings.cardPayment,
              subtitle: 'Visa, MasterCard, AMEX সাপোর্টেড',
              iconColor: AppColors.primary,
              icon: Icons.credit_card,
              value: AppStrings.cardPayment,
            ),
            _buildPaymentOption(
              title: AppStrings.cashOnDelivery,
              subtitle: 'পণ্য হাতে পেয়ে নগদ মূল্য প্রদান করুন',
              iconColor: AppColors.secondary,
              icon: Icons.payments_outlined,
              value: AppStrings.cashOnDelivery,
            ),

            const SizedBox(height: 24),

            // Order Item Preview
            const Text(
              'অর্ডারকৃত পণ্যসমূহ',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: cartItems.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item.product.title} (x${item.quantity})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          Text(
                            '৳${item.totalPrice.toInt()}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Pricing Summary Card
            Card(
              color: AppColors.primaryLight.withOpacity(0.3),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('মোট প্রদেয় অর্থ:'),
                        Text(
                          '৳${appState.totalAmount.toInt()}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  appState.placeOrder(
                    paymentMethod: _selectedPayment,
                    deliveryAddress: _selectedAddress,
                  );
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const OrderSuccessScreen()),
                  );
                },
                child: const Text(AppStrings.confirmOrder),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String subtitle,
    required Color iconColor,
    required IconData icon,
    required String value,
  }) {
    final isSelected = _selectedPayment == value;

    return GestureDetector(
      onTap: () => setState(() => _selectedPayment = value),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Row(
            children: [
              Radio<String>(
                value: value,
                groupValue: _selectedPayment,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _selectedPayment = val!),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
