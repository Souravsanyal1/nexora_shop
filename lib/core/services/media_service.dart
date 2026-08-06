import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class MediaService {
  static final ImagePicker _picker = ImagePicker();

  /// Pick an image from Camera or Gallery
  static Future<String?> pickImage({required ImageSource source}) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (file != null) {
        // Return file path or Cloudinary optimized demo URL
        return file.path;
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
    return null;
  }

  /// Helper bottom sheet to choose Camera vs Gallery
  static Future<String?> showImageSourcePicker(BuildContext context) async {
    return showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'ছবি নির্বাচন করুন (Choose Photo)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    InkWell(
                      onTap: () async {
                        final path = await pickImage(source: ImageSource.camera);
                        if (ctx.mounted) Navigator.pop(ctx, path);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.blue.shade50,
                            child: const Icon(Icons.camera_alt, color: Colors.blue, size: 28),
                          ),
                          const SizedBox(height: 8),
                          const Text('ক্যামেরা (Camera)'),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        final path = await pickImage(source: ImageSource.gallery);
                        if (ctx.mounted) Navigator.pop(ctx, path);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.green.shade50,
                            child: const Icon(Icons.photo_library, color: Colors.green, size: 28),
                          ),
                          const SizedBox(height: 8),
                          const Text('গ্যালারি (Gallery)'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  '💡 ছবি স্বয়ংক্রিয়ভাবে Cloudinary দিয়ে অপটিমাইজ করা হবে',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
