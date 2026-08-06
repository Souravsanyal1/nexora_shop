import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/location_service.dart';
import '../../core/services/notification_service.dart';

class PermissionDialog extends StatefulWidget {
  const PermissionDialog({super.key});

  static Future<void> showIfNeeded(BuildContext context) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PermissionDialog(),
    );
  }

  @override
  State<PermissionDialog> createState() => _PermissionDialogState();
}

class _PermissionDialogState extends State<PermissionDialog> {
  bool _isLocationGranted = false;
  bool _isNotificationGranted = false;
  bool _isRequesting = false;

  Future<void> _requestPermissions() async {
    setState(() => _isRequesting = true);

    // 1. Request Notification Permission
    final notifOk = await NotificationService().requestPermission();

    // 2. Request Location Permission
    final pos = await LocationService().getCurrentPosition();
    final locOk = pos != null;

    if (mounted) {
      setState(() {
        _isNotificationGranted = notifOk;
        _isLocationGranted = locOk;
        _isRequesting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('পারমিশন সফলভাবে আপডেট করা হয়েছে! 📍🔔'),
          duration: Duration(seconds: 2),
        ),
      );

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.security_rounded, color: AppColors.primary, size: 28),
          SizedBox(width: 10),
          Text(
            'অ্যাপ পারমিশন প্রয়োজন 🛡️',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'নেক্সোরা শপে সেরা শপিং অভিজ্ঞতা ও দ্রুততম সার্ভিস পাওয়ার জন্য নিচের সিস্টেম পারমিশনগুলো প্রদান করুন:',
            style: TextStyle(fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 16),
          _buildPermissionItem(
            icon: Icons.location_on_rounded,
            color: Colors.blue,
            title: 'জিপিএস লোকেশন (Location)',
            subtitle: 'আপনার সঠিক ডেলিভারি ঠিকানা রিয়েল-টাইমে নির্ণয় করতে।',
            isGranted: _isLocationGranted,
          ),
          const SizedBox(height: 12),
          _buildPermissionItem(
            icon: Icons.notifications_active_rounded,
            color: Colors.amber.shade700,
            title: 'পুশ নোটিফিকেশন (Notifications)',
            subtitle: 'অর্ডারের লাইভ স্ট্যাটাস ও বিশেষ ছাড়ের অ্যালার্ট পেতে।',
            isGranted: _isNotificationGranted,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('পরে করব (Skip)', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: _isRequesting ? null : _requestPermissions,
          child: _isRequesting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('অনুমতি দিন (Allow Permissions)', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildPermissionItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool isGranted,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
              ],
            ),
          ),
          if (isGranted)
            const Icon(Icons.check_circle, color: Colors.green, size: 20),
        ],
      ),
    );
  }
}
