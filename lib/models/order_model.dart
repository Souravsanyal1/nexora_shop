import 'cart_item_model.dart';

class OrderStatusStep {
  final String status;
  final DateTime timestamp;
  final String description;
  final bool isCompleted;

  OrderStatusStep({
    required this.status,
    required this.timestamp,
    required this.description,
    this.isCompleted = false,
  });
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String trackingId;
  final List<CartItemModel> items;
  final double totalAmount;
  final String status;
  final String paymentMethod;
  final String deliveryAddress;
  final DateTime orderDate;
  final List<OrderStatusStep> statusHistory;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.trackingId,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.paymentMethod,
    required this.deliveryAddress,
    required this.orderDate,
    required this.statusHistory,
  });
}
