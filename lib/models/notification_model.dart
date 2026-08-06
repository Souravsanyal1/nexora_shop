class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String? imageUrl;
  final String type; // 'promo', 'order', 'general'
  final DateTime timestamp;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    this.imageUrl,
    this.type = 'promo',
    required this.timestamp,
    this.isRead = false,
  });
}
