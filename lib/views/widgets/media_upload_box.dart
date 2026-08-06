import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/media_service.dart';

class MediaUploadBox extends StatelessWidget {
  final String? currentMediaUrl;
  final String title;
  final String hintText;
  final ValueChanged<String> onMediaSelected;
  final VoidCallback? onMediaRemoved;

  const MediaUploadBox({
    super.key,
    this.currentMediaUrl,
    this.title = 'মিডিয়া আপলোড (Photo / Video)',
    this.hintText = 'Drag and Drop assets here or tap to Browse',
    required onMediaSelected,
    this.onMediaRemoved,
  }) : onMediaSelected = onMediaSelected;

  @override
  Widget build(BuildContext context) {
    final hasMedia = currentMediaUrl != null && currentMediaUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty) ...[
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
        ],
        GestureDetector(
          onTap: () async {
            final selectedPath = await MediaService.showImageSourcePicker(context);
            if (selectedPath != null) {
              onMediaSelected(selectedPath);
            }
          },
          child: Container(
            width: double.infinity,
            height: 165,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF161922),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasMedia ? AppColors.primary : Colors.white24,
                width: 1.5,
                style: BorderStyle.solid,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: hasMedia
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.network(
                          currentMediaUrl!,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.movie_creation_outlined, color: Colors.white, size: 48),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Row(
                          children: [
                            Container(
                              decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                              child: IconButton(
                                icon: const Icon(Icons.edit, color: Colors.white, size: 18),
                                onPressed: () async {
                                  final path = await MediaService.showImageSourcePicker(context);
                                  if (path != null) onMediaSelected(path);
                                },
                              ),
                            ),
                            if (onMediaRemoved != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                child: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent, size: 18),
                                  onPressed: onMediaRemoved,
                                ),
                              ),
                            ]
                          ],
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2C3246).withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.cloud_upload_outlined, color: Color(0xFF6B8EFF), size: 30),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            hintText,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Or',
                            style: TextStyle(color: Colors.white38, fontSize: 11),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0084FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Browse',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
