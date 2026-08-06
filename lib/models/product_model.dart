class ProductModel {
  final String id;
  final String title;
  final double price;
  final double? originalPrice;
  final double rating;
  final int reviewCount;
  final List<String> images;
  final String? videoUrl;
  final String category;
  final List<String> colors;
  final List<String> sizes;
  final String description;
  final Map<String, String> specifications;
  final bool isTrending;
  final bool isNew;
  final int stock;

  const ProductModel({
    required this.id,
    required this.title,
    required this.price,
    this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.images,
    this.videoUrl,
    required this.category,
    required this.colors,
    required this.sizes,
    required this.description,
    required this.specifications,
    this.isTrending = false,
    this.isNew = false,
    required this.stock,
  });

  int get discountPercentage {
    if (originalPrice == null || originalPrice! <= price) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }
}
