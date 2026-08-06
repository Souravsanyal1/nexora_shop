import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class MediaService {
  static final ImagePicker _picker = ImagePicker();

  /// Pick an image from Camera or Gallery with fallback
  static Future<String?> pickImage({required ImageSource source}) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (file != null) {
        return file.path;
      }
    } on PlatformException catch (e) {
      debugPrint('PlatformException in ImagePicker channel: $e');
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
    return null;
  }

  /// Helper bottom sheet to choose Camera vs Gallery vs Direct URL
  static Future<String?> showImageSourcePicker(BuildContext context) async {
    final result = await showModalBottomSheet<String>(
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
                        if (path != null && ctx.mounted) {
                          Navigator.pop(ctx, path);
                        } else if (ctx.mounted) {
                          // Fallback URL Dialog if native picker channel is not re-linked
                          final url = await _showUrlInputDialog(ctx);
                          if (ctx.mounted) Navigator.pop(ctx, url);
                        }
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
                        if (path != null && ctx.mounted) {
                          Navigator.pop(ctx, path);
                        } else if (ctx.mounted) {
                          final url = await _showUrlInputDialog(ctx);
                          if (ctx.mounted) Navigator.pop(ctx, url);
                        }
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
                    InkWell(
                      onTap: () async {
                        final url = await _showUrlInputDialog(ctx);
                        if (ctx.mounted) Navigator.pop(ctx, url);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.purple.shade50,
                            child: const Icon(Icons.link, color: Colors.purple, size: 28),
                          ),
                          const SizedBox(height: 8),
                          const Text('ওয়েব URL (Direct)'),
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
    return result;
  }

  /// Dialog fallback to input Image/Video URL manually
  static Future<String?> _showUrlInputDialog(BuildContext context) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ছবি বা মিডিয়া URL বসান'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Image / Video URL',
                hintText: 'https://images.unsplash.com/...',
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('Sample Smartwatch Photo'),
                  onPressed: () {
                    controller.text = 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800';
                  },
                ),
                ActionChip(
                  label: const Text('Sample Jamdani Saree'),
                  onPressed: () {
                    controller.text = 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?w=800';
                  },
                ),
              ],
            )
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx, controller.text.trim());
            },
            child: const Text('সংরক্ষণ করুন'),
          ),
        ],
      ),
    );
  }
}
