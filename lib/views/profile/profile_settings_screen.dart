import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_state_providers.dart';
import '../widgets/media_upload_box.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'মোঃ আরিফুল ইসলাম');
    _phoneController = TextEditingController(text: '+880 1712-345678');
    _emailController = TextEditingController(text: 'ariful@nexora.com');
    _addressController = TextEditingController(text: 'হাউজ ২৪, রোড ০৭, ধানমন্ডি, ঢাকা');
    _avatarUrl = 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('প্রোফাইল ও একাউন্ট সেটিংস'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Media Upload Box for Profile Photo
              MediaUploadBox(
                title: 'প্রোফাইল ছবি আপলোড (Profile Avatar)',
                hintText: 'Drag and Drop profile photo or tap to Browse',
                currentMediaUrl: _avatarUrl,
                onMediaSelected: (newPath) {
                  setState(() => _avatarUrl = newPath);
                },
                onMediaRemoved: () {
                  setState(() => _avatarUrl = null);
                },
              ),
              const SizedBox(height: 24),

              const Text('ব্যক্তিগত তথ্য (Personal Info)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              // Full Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'পূর্ণ নাম',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'আপনার নাম লিখুন' : null,
              ),
              const SizedBox(height: 12),

              // Phone Number
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'মোবাইল নম্বর',
                  prefixIcon: Icon(Icons.phone_android),
                ),
              ),
              const SizedBox(height: 12),

              // Email Address
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'ইমেইল অ্যাড্রেস',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 12),

              // Delivery Address
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'ডিফল্ট ডেলিভারি ঠিকানা',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 24),

              const Text('অ্যাপ সেটিংস (App Preferences)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),

              // Dark Theme Toggle
              Card(
                child: SwitchListTile(
                  title: const Text('ডার্ক মোড (Dark Theme)'),
                  subtitle: const Text('চোখের আরামের জন্য ডার্ক থিম ব্যবহার করুন'),
                  secondary: Icon(
                    appState.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                    color: AppColors.primary,
                  ),
                  value: appState.isDarkMode,
                  onChanged: (val) {
                    appState.toggleTheme();
                  },
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 3,
                  ),
                  icon: const Icon(Icons.save_rounded, color: Colors.white),
                  label: const Text(
                    'পরিবর্তনগুলো সংরক্ষণ করুন (Save Settings)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('আপনার সেটিংস সফলভাবে আপডেট করা হয়েছে! 🎉')),
                      );
                      Navigator.pop(context);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
