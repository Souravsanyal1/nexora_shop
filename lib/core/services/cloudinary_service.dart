import 'package:cloudinary_url_gen/cloudinary.dart';

class CloudinaryService {
  static const String cloudName = 'nxxs4wxu';
  static const String apiKey = '687192989859633';
  static const String apiSecret = 'dZTbZNC1YYcZvcEbckG5QhyZsWY';

  static final Cloudinary cloudinary = Cloudinary.fromCloudName(cloudName: cloudName);

  /// Generate an optimized Cloudinary Image URL with auto-quality and formatting
  static String getOptimizedImageUrl(String publicIdOrUrl, {int? width, int? height, String crop = 'fill'}) {
    if (publicIdOrUrl.startsWith('http://') || publicIdOrUrl.startsWith('https://')) {
      // If it's already a full Cloudinary or external URL, apply transformation params if Cloudinary
      if (publicIdOrUrl.contains('cloudinary.com')) {
        final transform = 'f_auto,q_auto${width != null ? ',w_$width' : ''}${height != null ? ',h_$height' : ''},c_$crop';
        return publicIdOrUrl.replaceFirst('/upload/', '/upload/$transform/');
      }
      return publicIdOrUrl;
    }

    final transform = 'f_auto,q_auto${width != null ? ',w_$width' : ''}${height != null ? ',h_$height' : ''},c_$crop';
    return 'https://res.cloudinary.com/$cloudName/image/upload/$transform/$publicIdOrUrl';
  }

  /// Generate an optimized Cloudinary Video URL
  static String getOptimizedVideoUrl(String publicIdOrUrl) {
    if (publicIdOrUrl.startsWith('http://') || publicIdOrUrl.startsWith('https://')) {
      return publicIdOrUrl;
    }
    return 'https://res.cloudinary.com/$cloudName/video/upload/f_auto,q_auto/$publicIdOrUrl';
  }

  // Pre-configured Cloudinary Sample Image CDN URLs for Nexora Shop Demo
  static const String banner1 = 'https://res.cloudinary.com/nxxs4wxu/image/upload/f_auto,q_auto,w_1200,c_fill/v1/nexora/banner_electronics.jpg';
  static const String banner2 = 'https://res.cloudinary.com/nxxs4wxu/image/upload/f_auto,q_auto,w_1200,c_fill/v1/nexora/banner_fashion.jpg';
  static const String banner3 = 'https://res.cloudinary.com/nxxs4wxu/image/upload/f_auto,q_auto,w_1200,c_fill/v1/nexora/banner_gadgets.jpg';

  static const String categoryElectronics = 'https://res.cloudinary.com/demo/image/upload/f_auto,q_auto,w_300,h_300,c_fill/cld-sample-3.jpg';
  static const String categoryFashion = 'https://res.cloudinary.com/demo/image/upload/f_auto,q_auto,w_300,h_300,c_fill/sample.jpg';
  static const String categoryFootwear = 'https://res.cloudinary.com/demo/image/upload/f_auto,q_auto,w_300,h_300,c_fill/cld-sample-5.jpg';
  static const String categoryGroceries = 'https://res.cloudinary.com/demo/image/upload/f_auto,q_auto,w_300,h_300,c_fill/food/spices.jpg';

  static const String sampleVideo = 'https://res.cloudinary.com/demo/video/upload/f_auto,q_auto/dog.mp4';
}
