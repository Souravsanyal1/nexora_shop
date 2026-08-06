import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../models/cart_item_model.dart';
import '../../models/order_model.dart';
import '../../models/notification_model.dart';
import 'cloudinary_service.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _productsRef => _db.collection('products');
  CollectionReference get _categoriesRef => _db.collection('categories');
  CollectionReference get _ordersRef => _db.collection('orders');
  CollectionReference get _notificationsRef => _db.collection('notifications');

  /// Stream of real-time Products from Firestore
  Stream<List<ProductModel>> getProductsStream() {
    return _productsRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return ProductModel(
          id: doc.id,
          title: data['title'] ?? '',
          price: (data['price'] ?? 0).toDouble(),
          originalPrice: data['originalPrice'] != null ? (data['originalPrice'] as num).toDouble() : null,
          rating: (data['rating'] ?? 5.0).toDouble(),
          reviewCount: data['reviewCount'] ?? 0,
          images: List<String>.from(data['images'] ?? []),
          videoUrl: data['videoUrl'],
          category: data['category'] ?? '',
          colors: List<String>.from(data['colors'] ?? ['Default']),
          sizes: List<String>.from(data['sizes'] ?? ['Standard']),
          description: data['description'] ?? '',
          specifications: Map<String, String>.from(data['specifications'] ?? {}),
          isTrending: data['isTrending'] ?? false,
          isNew: data['isNew'] ?? false,
          stock: data['stock'] ?? 0,
        );
      }).toList();
    });
  }

  /// Stream of real-time Categories from Firestore
  Stream<List<CategoryModel>> getCategoriesStream() {
    return _categoriesRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return CategoryModel(
          id: doc.id,
          name: data['name'] ?? '',
          imageUrl: data['imageUrl'] ?? '',
          icon: _getIconData(data['iconName'] ?? 'shopping_bag'),
          subCategories: List<String>.from(data['subCategories'] ?? []),
        );
      }).toList();
    });
  }

  /// Stream of real-time Orders from Firestore
  Stream<List<OrderModel>> getOrdersStream() {
    return _ordersRef.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final itemsData = (data['items'] as List<dynamic>? ?? []);
        
        final items = itemsData.map((item) {
          final pMap = item['product'] as Map<String, dynamic>;
          final prod = ProductModel(
            id: pMap['id'] ?? '',
            title: pMap['title'] ?? '',
            price: (pMap['price'] ?? 0).toDouble(),
            rating: (pMap['rating'] ?? 5.0).toDouble(),
            reviewCount: pMap['reviewCount'] ?? 0,
            images: List<String>.from(pMap['images'] ?? []),
            category: pMap['category'] ?? '',
            colors: List<String>.from(pMap['colors'] ?? []),
            sizes: List<String>.from(pMap['sizes'] ?? []),
            description: pMap['description'] ?? '',
            specifications: Map<String, String>.from(pMap['specifications'] ?? {}),
            stock: pMap['stock'] ?? 0,
          );
          return CartItemModel(
            product: prod,
            quantity: item['quantity'] ?? 1,
            selectedColor: item['selectedColor'],
            selectedSize: item['selectedSize'],
          );
        }).toList();

        final statusHistoryData = (data['statusHistory'] as List<dynamic>? ?? []);
        final statusHistory = statusHistoryData.map((s) {
          return OrderStatusStep(
            status: s['status'] ?? '',
            timestamp: (s['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
            description: s['description'] ?? '',
            isCompleted: s['isCompleted'] ?? false,
          );
        }).toList();

        return OrderModel(
          id: doc.id,
          orderNumber: data['orderNumber'] ?? '',
          trackingId: data['trackingId'] ?? '',
          items: items,
          totalAmount: (data['totalAmount'] ?? 0).toDouble(),
          status: data['status'] ?? 'Pending',
          paymentMethod: data['paymentMethod'] ?? 'COD',
          deliveryAddress: data['deliveryAddress'] ?? '',
          orderDate: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          statusHistory: statusHistory,
        );
      }).toList();
    });
  }

  /// Create a new real-time order in Firestore
  Future<void> saveOrder(OrderModel order) async {
    final docRef = _ordersRef.doc(order.id);
    await docRef.set({
      'orderNumber': order.orderNumber,
      'trackingId': order.trackingId,
      'totalAmount': order.totalAmount,
      'status': order.status,
      'paymentMethod': order.paymentMethod,
      'deliveryAddress': order.deliveryAddress,
      'createdAt': FieldValue.serverTimestamp(),
      'items': order.items.map((item) => {
        'quantity': item.quantity,
        'selectedColor': item.selectedColor,
        'selectedSize': item.selectedSize,
        'product': {
          'id': item.product.id,
          'title': item.product.title,
          'price': item.product.price,
          'images': item.product.images,
          'category': item.product.category,
          'description': item.product.description,
          'specifications': item.product.specifications,
        }
      }).toList(),
      'statusHistory': order.statusHistory.map((s) => {
        'status': s.status,
        'description': s.description,
        'timestamp': Timestamp.fromDate(s.timestamp),
        'isCompleted': s.isCompleted,
      }).toList(),
    });
  }

  /// Add product to Firestore
  Future<void> addProduct(ProductModel product) async {
    await _productsRef.doc(product.id).set({
      'title': product.title,
      'price': product.price,
      'originalPrice': product.originalPrice,
      'rating': product.rating,
      'reviewCount': product.reviewCount,
      'images': product.images,
      'videoUrl': product.videoUrl,
      'category': product.category,
      'colors': product.colors,
      'sizes': product.sizes,
      'description': product.description,
      'specifications': product.specifications,
      'isTrending': product.isTrending,
      'isNew': product.isNew,
      'stock': product.stock,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update existing product in Firestore
  Future<void> updateProduct(ProductModel product) async {
    await _productsRef.doc(product.id).update({
      'title': product.title,
      'price': product.price,
      'originalPrice': product.originalPrice,
      'images': product.images,
      'videoUrl': product.videoUrl,
      'category': product.category,
      'colors': product.colors,
      'sizes': product.sizes,
      'description': product.description,
      'specifications': product.specifications,
      'isTrending': product.isTrending,
      'isNew': product.isNew,
      'stock': product.stock,
    });
  }

  /// Delete product from Firestore
  Future<void> deleteProduct(String productId) async {
    await _productsRef.doc(productId).delete();
  }

  /// Add Category to Firestore
  Future<void> addCategory(CategoryModel category) async {
    await _categoriesRef.doc(category.id).set({
      'name': category.name,
      'imageUrl': category.imageUrl,
      'iconName': 'shopping_bag',
      'subCategories': category.subCategories,
    });
  }

  /// Update Order Status in Real-Time (Used by Admin Dashboard)
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _ordersRef.doc(orderId).update({
      'status': newStatus,
    });
  }

  /// Stream of Notifications from Firestore
  Stream<List<NotificationModel>> getNotificationsStream() {
    return _notificationsRef.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return NotificationModel(
          id: doc.id,
          title: data['title'] ?? '',
          body: data['body'] ?? '',
          imageUrl: data['imageUrl'],
          type: data['type'] ?? 'promo',
          timestamp: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          isRead: data['isRead'] ?? false,
        );
      }).toList();
    });
  }

  /// Send Push / Broadcast Notification from Admin
  Future<void> sendPushNotification(NotificationModel notification) async {
    await _notificationsRef.doc(notification.id).set({
      'title': notification.title,
      'body': notification.body,
      'imageUrl': notification.imageUrl,
      'type': notification.type,
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    });
  }

  /// Helper to convert icon name to IconData
  IconData _getIconData(String name) {
    switch (name) {
      case 'devices':
        return Icons.devices;
      case 'checkroom':
        return Icons.checkroom;
      case 'kitchen':
        return Icons.kitchen;
      case 'local_grocery_store':
        return Icons.local_grocery_store;
      case 'spa':
        return Icons.spa;
      case 'fitness_center':
        return Icons.fitness_center;
      default:
        return Icons.shopping_bag;
    }
  }

  /// Auto seed initial sample categories & products into Firebase if empty
  Future<void> seedInitialDataIfEmpty() async {
    try {
      final pSnap = await _productsRef.limit(1).get();
      if (pSnap.docs.isEmpty) {
        final initialProducts = [
          {
            'title': 'Nexora Pro Smart Watch v8 with Amoled Display',
            'price': 2490.0,
            'originalPrice': 3500.0,
            'rating': 4.8,
            'reviewCount': 124,
            'images': [
              CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800'),
              CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=800'),
            ],
            'videoUrl': CloudinaryService.sampleVideo,
            'category': 'ইলেকট্রনিক্স',
            'colors': ['Black', 'Silver', 'Navy Blue'],
            'sizes': ['Standard'],
            'description': 'অ্যালুমিনিয়াম ফ্রেম, ১.৮৫ ইঞ্চি AMOLED ডিসপ্লে, রিয়েল-টাইম হার্ট রেট ও SPO2 ট্র্যাকিং।',
            'specifications': {
              'Display': '1.85" AMOLED Touch Screen',
              'Battery': '320 mAh (up to 7 days)',
              'Water Resistance': 'IP68 Standard',
            },
            'isTrending': true,
            'isNew': true,
            'stock': 45,
          },
          {
            'title': 'প্রিমিয়াম প্রিমিয়াম জামদানি শাড়ি (রয়েল ব্লু)',
            'price': 4500.0,
            'originalPrice': 6200.0,
            'rating': 4.9,
            'reviewCount': 89,
            'images': [
              CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1610030469983-98e550d6193c?w=800'),
            ],
            'category': 'ফ্যাশন',
            'colors': ['Royal Blue', 'Red Gold'],
            'sizes': ['Free Size (12 Hand)'],
            'description': '১০০% খাঁটি সুতি ও রেশম সুতার নিখুঁত হাতে বোনা ট্র্যাডিশনাল ঢাকাই জামদানি শাড়ি।',
            'specifications': {
              'Fabric': 'Premium Handloom Cotton-Silk Blend',
              'Length': '12 Hands (Standard)',
            },
            'isTrending': true,
            'isNew': false,
            'stock': 12,
          },
          {
            'title': 'Wireless Active Noise Cancelling Earbuds',
            'price': 1850.0,
            'originalPrice': 2400.0,
            'rating': 4.6,
            'reviewCount': 215,
            'images': [
              CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=800'),
            ],
            'videoUrl': CloudinaryService.sampleVideo,
            'category': 'ইলেকট্রনিক্স',
            'colors': ['Matte Black', 'Pearl White'],
            'sizes': ['Standard'],
            'description': '৩০ ডেসিবেল নয়েজ ক্যানসেলেশন, বাস বুস্ট অডিও মোড, টাইপ-সি ফাস্ট চার্জিং।',
            'specifications': {
              'Driver': '12mm Dynamic Bass Boost',
              'Playtime': '30 Hours with Case',
            },
            'isTrending': true,
            'isNew': true,
            'stock': 80,
          },
          {
            'title': 'এক্সক্লুসিভ কটন চেইক্স কাবলি পাঞ্জাবী',
            'price': 1950.0,
            'originalPrice': 2800.0,
            'rating': 4.7,
            'reviewCount': 64,
            'images': [
              CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=800'),
            ],
            'category': 'ফ্যাশন',
            'colors': ['White', 'Navy Blue'],
            'sizes': ['M (38)', 'L (40)', 'XL (42)'],
            'description': 'আধুনিক কটন ফেব্রিক দিয়ে তৈরি স্টাইলিশ কাবলি কাটিং পাঞ্জাবী।',
            'specifications': {
              'Material': '100% Premium Organic Cotton',
            },
            'isTrending': false,
            'isNew': true,
            'stock': 30,
          },
        ];

        for (var p in initialProducts) {
          await _productsRef.add(p);
        }
      }

      final cSnap = await _categoriesRef.limit(1).get();
      if (cSnap.docs.isEmpty) {
        final initialCategories = [
          {
            'name': 'ইলেকট্রনিক্স',
            'imageUrl': 'https://images.unsplash.com/photo-1498049860654-af1a5c566876?w=300',
            'iconName': 'devices',
            'subCategories': ['স্মার্টফোন', 'ল্যাপটপ', 'স্মার্টওয়াচ', 'হেডফোন'],
          },
          {
            'name': 'ফ্যাশন',
            'imageUrl': 'https://images.unsplash.com/photo-1445205170230-053b83016050?w=300',
            'iconName': 'checkroom',
            'subCategories': ['পাঞ্জাবী', 'শাড়ি', 'টি-শার্ট', 'জিন্স'],
          },
          {
            'name': 'হোম অ্যাপ্লায়েন্স',
            'imageUrl': 'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?w=300',
            'iconName': 'kitchen',
            'subCategories': ['রাইস কুকার', 'ব্লেন্ডার', 'রেফ্রিজারেটর'],
          },
          {
            'name': 'গ্রোসারি',
            'imageUrl': 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=300',
            'iconName': 'local_grocery_store',
            'subCategories': ['চাল-ডাল', 'তেল', 'মসলা'],
          },
        ];

        for (var c in initialCategories) {
          await _categoriesRef.add(c);
        }
      }
    } catch (e) {
      debugPrint('Firestore seed error: $e');
    }
  }
}
