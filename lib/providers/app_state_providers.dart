import 'dart:async';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/notification_model.dart';
import '../core/services/firestore_service.dart';
import '../core/services/cloudinary_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/location_service.dart';

class AppStateProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final LocationService _locationService = LocationService();

  // User Profile State
  UserModel _currentUser = UserModel(
    name: 'মোঃ আরিফুল ইসলাম',
    email: 'ariful@nexora.com',
    phone: '+880 1712-345678',
  );
  UserModel get currentUser => _currentUser;

  void updateUserProfile({
    String? name,
    String? email,
    String? phone,
    String? profileImage,
  }) {
    _currentUser = _currentUser.copyWith(
      name: name,
      email: email,
      phone: phone,
      profileImage: profileImage,
    );
    notifyListeners();
  }

  void loginOrRegisterUser({
    String? name,
    String? email,
    String? phone,
  }) {
    final newName = (name != null && name.trim().isNotEmpty) ? name.trim() : _currentUser.name;
    final newEmail = (email != null && email.trim().isNotEmpty) ? email.trim() : _currentUser.email;
    final newPhone = (phone != null && phone.trim().isNotEmpty) ? phone.trim() : _currentUser.phone;

    _currentUser = UserModel(
      name: newName,
      email: newEmail,
      phone: newPhone,
      profileImage: _currentUser.profileImage,
    );
    notifyListeners();
  }

  StreamSubscription<List<ProductModel>>? _productsSub;
  StreamSubscription<List<CategoryModel>>? _categoriesSub;
  StreamSubscription<List<OrderModel>>? _ordersSub;
  StreamSubscription<List<NotificationModel>>? _notificationsSub;

  // Live Location State
  String _userLocation = 'ধানমন্ডি, ঢাকা';
  String get userLocation => _userLocation;

  bool _isFetchingLocation = false;
  bool get isFetchingLocation => _isFetchingLocation;

  Future<void> fetchAndUpdateUserLocation() async {
    _isFetchingLocation = true;
    notifyListeners();

    final position = await _locationService.getCurrentPosition();
    if (position != null) {
      final address = await _locationService.getAddressFromPosition(position);
      _userLocation = address;
    }

    _isFetchingLocation = false;
    notifyListeners();
  }

  void updateUserLocation(String address) {
    _userLocation = address;
    notifyListeners();
  }

  // Real-time Lists with initial offline fallbacks
  List<ProductModel> _products = defaultProducts;
  List<ProductModel> get products => List.unmodifiable(_products);

  List<CategoryModel> _categories = defaultCategories;
  List<CategoryModel> get categories => List.unmodifiable(_categories);

  List<OrderModel> _orders = [];
  List<OrderModel> get orders => List.unmodifiable(_orders);

  List<NotificationModel> _notifications = [];
  List<NotificationModel> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationsCount => _notifications.where((n) => !n.isRead).length;

  // Theme state
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  AppStateProvider() {
    _initRealTimeSync();
  }

  Future<void> _initRealTimeSync() async {
    try {
      // Seed sample data if Firestore collections are empty
      await _firestoreService.seedInitialDataIfEmpty();

      // Listen to Products in real-time
      _productsSub = _firestoreService.getProductsStream().listen((productList) {
        if (productList.isNotEmpty) {
          _products = productList;
          notifyListeners();
        }
      }, onError: (e) {
        debugPrint('Firestore products stream error: $e');
      });

      // Listen to Categories in real-time
      _categoriesSub = _firestoreService.getCategoriesStream().listen((categoryList) {
        if (categoryList.isNotEmpty) {
          _categories = categoryList;
          notifyListeners();
        }
      }, onError: (e) {
        debugPrint('Firestore categories stream error: $e');
      });

      // Listen to Orders in real-time
      _ordersSub = _firestoreService.getOrdersStream().listen((orderList) {
        _orders = orderList;
        notifyListeners();
      }, onError: (e) {
        debugPrint('Firestore orders stream error: $e');
      });

      // Listen to Notifications in real-time
      _notificationsSub = _firestoreService.getNotificationsStream().listen((notifList) {
        _notifications = notifList;
        notifyListeners();
      }, onError: (e) {
        debugPrint('Firestore notifications stream error: $e');
      });
    } catch (e) {
      debugPrint('Firestore init error: $e');
    }
  }

  @override
  void dispose() {
    _productsSub?.cancel();
    _categoriesSub?.cancel();
    _ordersSub?.cancel();
    _notificationsSub?.cancel();
    super.dispose();
  }

  /// Admin Send Broadcast Push Notification
  Future<void> sendPushNotification({
    required String title,
    required String body,
    String? imageUrl,
  }) async {
    final newNotif = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: body,
      imageUrl: imageUrl,
      timestamp: DateTime.now(),
    );
    _notifications = [newNotif, ..._notifications];
    notifyListeners();

    try {
      await _firestoreService.sendPushNotification(newNotif);
      // Trigger system tray notification on device
      await NotificationService().showNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
      );
    } catch (e) {
      debugPrint('Send notification firestore error: $e');
    }
  }

  // Cart state
  final List<CartItemModel> _cartItems = [];
  List<CartItemModel> get cartItems => List.unmodifiable(_cartItems);

  double get subtotal => _cartItems.fold(0, (sum, item) => sum + item.totalPrice);
  double get deliveryCharge => _cartItems.isEmpty ? 0 : 60.0;
  double get tax => subtotal * 0.05;
  double get totalAmount => subtotal + deliveryCharge + tax;

  void addToCart(ProductModel product, {String? color, String? size, int quantity = 1}) {
    final existingIndex = _cartItems.indexWhere(
      (item) => item.product.id == product.id && item.selectedColor == color && item.selectedSize == size,
    );

    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity += quantity;
    } else {
      _cartItems.add(CartItemModel(
        product: product,
        quantity: quantity,
        selectedColor: color,
        selectedSize: size,
      ));
    }
    notifyListeners();
  }

  void updateQuantity(CartItemModel item, int delta) {
    item.quantity += delta;
    if (item.quantity <= 0) {
      _cartItems.remove(item);
    }
    notifyListeners();
  }

  void removeFromCart(CartItemModel item) {
    _cartItems.remove(item);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  // Wishlist state
  final List<ProductModel> _wishlist = [];
  List<ProductModel> get wishlist => List.unmodifiable(_wishlist);

  bool isInWishlist(String productId) {
    return _wishlist.any((p) => p.id == productId);
  }

  void toggleWishlist(ProductModel product) {
    if (isInWishlist(product.id)) {
      _wishlist.removeWhere((p) => p.id == product.id);
    } else {
      _wishlist.add(product);
    }
    notifyListeners();
  }

  // Real-Time Firestore Order Placement
  Future<void> placeOrder({
    required String paymentMethod,
    required String deliveryAddress,
  }) async {
    final orderId = DateTime.now().millisecondsSinceEpoch.toString();
    final newOrder = OrderModel(
      id: orderId,
      orderNumber: 'SD-2026-${1000 + _orders.length + 1}',
      trackingId: 'TRK${orderId.substring(orderId.length - 7)}',
      items: List.from(_cartItems),
      totalAmount: totalAmount,
      status: 'Pending',
      paymentMethod: paymentMethod,
      deliveryAddress: deliveryAddress,
      orderDate: DateTime.now(),
      statusHistory: [
        OrderStatusStep(
          status: 'অর্ডার প্লেস করা হয়েছে',
          timestamp: DateTime.now(),
          description: 'আপনার অর্ডারটি সফলভাবে গ্রহণ করা হয়েছে।',
          isCompleted: true,
        ),
        OrderStatusStep(
          status: 'প্রসেসিং',
          timestamp: DateTime.now().add(const Duration(hours: 2)),
          description: 'পণ্য প্যাকেজিং করা হচ্ছে।',
          isCompleted: false,
        ),
        OrderStatusStep(
          status: 'শিপড',
          timestamp: DateTime.now().add(const Duration(hours: 12)),
          description: 'কুরিয়ার সার্ভিসে হস্তান্তর করা হয়েছে।',
          isCompleted: false,
        ),
        OrderStatusStep(
          status: 'ডেলিভারড',
          timestamp: DateTime.now().add(const Duration(days: 2)),
          description: 'পণ্য গ্রাহকের কাছে পৌঁছে দেওয়া হয়েছে।',
          isCompleted: false,
        ),
      ],
    );

    // Save to Firestore in real-time
    await _firestoreService.saveOrder(newOrder);
    clearCart();
  }

  /// Real-Time Order Status Update (Admin command)
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _firestoreService.updateOrderStatus(orderId, newStatus);
    await NotificationService().showNotification(
      id: orderId.hashCode,
      title: 'অর্ডার আপডেট 📦',
      body: 'আপনার অর্ডারের স্ট্যাটাস পরিবর্তন হয়ে "$newStatus" হয়েছে।',
    );
  }

  /// Real-Time Admin Product Add
  Future<void> addProduct(ProductModel product) async {
    _products = [product, ..._products];
    notifyListeners();
    try {
      await _firestoreService.addProduct(product);
    } catch (e) {
      debugPrint('Add product firestore error: $e');
    }
  }

  /// Real-Time Admin Product Update
  Future<void> updateProduct(ProductModel product) async {
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      final updatedList = List<ProductModel>.from(_products);
      updatedList[idx] = product;
      _products = updatedList;
      notifyListeners();
    }
    try {
      await _firestoreService.updateProduct(product);
    } catch (e) {
      debugPrint('Update product firestore error: $e');
    }
  }

  /// Real-Time Admin Product Delete
  Future<void> deleteProduct(String productId) async {
    _products = _products.where((p) => p.id != productId).toList();
    notifyListeners();
    try {
      await _firestoreService.deleteProduct(productId);
    } catch (e) {
      debugPrint('Delete product firestore error: $e');
    }
  }

  /// Real-Time Admin Category Add
  Future<void> addCategory(CategoryModel category) async {
    _categories = [..._categories, category];
    notifyListeners();
    try {
      await _firestoreService.addCategory(category);
    } catch (e) {
      debugPrint('Add category firestore error: $e');
    }
  }
}

// Fallback initial data when offline or loading Firestore
final List<CategoryModel> defaultCategories = const [
  CategoryModel(
    id: 'c1',
    name: 'ইলেকট্রনিক্স',
    imageUrl: 'https://images.unsplash.com/photo-1498049860654-af1a5c566876?w=300',
    icon: Icons.devices,
    subCategories: ['স্মার্টফোন', 'ল্যাপটপ', 'স্মার্টওয়াচ', 'হেডফোন', 'ক্যামেরা'],
  ),
  CategoryModel(
    id: 'c2',
    name: 'ফ্যাশন',
    imageUrl: 'https://images.unsplash.com/photo-1445205170230-053b83016050?w=300',
    icon: Icons.checkroom,
    subCategories: ['পাঞ্জাবী', 'শাড়ি', 'টি-শার্ট', 'জিন্স', 'জুতা'],
  ),
  CategoryModel(
    id: 'c3',
    name: 'হোম অ্যাপ্লায়েন্স',
    imageUrl: 'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?w=300',
    icon: Icons.kitchen,
    subCategories: ['রাইস কুকার', 'ব্লেন্ডার', 'রেফ্রিজারেটর', 'এসি', 'ওভেন'],
  ),
  CategoryModel(
    id: 'c4',
    name: 'গ্রোসারি',
    imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=300',
    icon: Icons.local_grocery_store,
    subCategories: ['চাল-ডাল', 'তেল', 'মসলা', 'স্ন্যাকস', 'প্যাকড ফুড'],
  ),
  CategoryModel(
    id: 'c5',
    name: 'বিউটি ও কেয়ার',
    imageUrl: 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=300',
    icon: Icons.spa,
    subCategories: ['স্কিনকেয়ার', 'মেকআপ', 'হেয়ার কেয়ার', 'পারফিউম'],
  ),
  CategoryModel(
    id: 'c6',
    name: 'স্পোর্টস ও ফিটনেস',
    imageUrl: 'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=300',
    icon: Icons.fitness_center,
    subCategories: ['ক্রিকেট', 'ফুটবল', 'জিম ইক্যুইপমেন্ট', 'সাইকেল'],
  ),
];

final List<ProductModel> defaultProducts = [
  ProductModel(
    id: 'p1',
    title: 'Nexora Pro Smart Watch v8 with Amoled Display',
    price: 2490.0,
    originalPrice: 3500.0,
    rating: 4.8,
    reviewCount: 124,
    images: [
      CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800'),
      CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=800'),
    ],
    videoUrl: CloudinaryService.sampleVideo,
    category: 'ইলেকট্রনিক্স',
    colors: ['Black', 'Silver', 'Navy Blue'],
    sizes: ['Standard'],
    description: 'অ্যালুমিনিয়াম ফ্রেম, ১.৮৫ ইঞ্চি AMOLED ডিসপ্লে, রিয়েল-টাইম হার্ট রেট ও SPO2 ট্র্যাকিং, ৭ দিনের ব্যাটারি লাইফ সহ ওয়াটারপ্রুফ স্পেসিফিকেশন।',
    specifications: {
      'Display': '1.85" AMOLED Touch Screen',
      'Battery': '320 mAh (up to 7 days)',
      'Water Resistance': 'IP68 Standard',
      'Connectivity': 'Bluetooth 5.3',
      'Warranty': '1 Year Official Warranty'
    },
    isTrending: true,
    isNew: true,
    stock: 45,
  ),
  ProductModel(
    id: 'p2',
    title: 'প্রিমিয়াম প্রিমিয়াম জামদানি শাড়ি (রয়েল ব্লু)',
    price: 4500.0,
    originalPrice: 6200.0,
    rating: 4.9,
    reviewCount: 89,
    images: [
      CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1610030469983-98e550d6193c?w=800'),
      CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1583391733956-3750e0ff4e8b?w=800'),
    ],
    category: 'ফ্যাশন',
    colors: ['Royal Blue', 'Red Gold', 'Pastel Pink'],
    sizes: ['Free Size (12 Hand)'],
    description: '১০০% খাঁটি সুতি ও রেশম সুতার নিখুঁত হাতে বোনা ট্র্যাডিশনাল ঢাকাই জামদানি শাড়ি। সব ধরণের অনুষ্ঠান ও উৎসবে পরিধানের উপযোগী।',
    specifications: {
      'Fabric': 'Premium Handloom Cotton-Silk Blend',
      'Length': '12 Hands (Standard)',
      'Blouse Piece': 'Included',
      'Origin': 'Dhakai Jamdani Heritage'
    },
    isTrending: true,
    isNew: false,
    stock: 12,
  ),
  ProductModel(
    id: 'p3',
    title: 'Wireless Active Noise Cancelling Earbuds',
    price: 1850.0,
    originalPrice: 2400.0,
    rating: 4.6,
    reviewCount: 215,
    images: [
      CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=800'),
      CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1572536147248-ac59a8abfa4b?w=800'),
    ],
    videoUrl: CloudinaryService.sampleVideo,
    category: 'ইলেকট্রনিক্স',
    colors: ['Matte Black', 'Pearl White'],
    sizes: ['Standard'],
    description: '৩০ ডেসিবেল নয়েজ ক্যানসেলেশন, বাস বুস্ট অডিও মোড, টাইপ-সি ফাস্ট চার্জিং এবং গেমার্সদের জন্য আল্ট্রা লো লেটেন্সি মোড।',
    specifications: {
      'Driver': '12mm Dynamic Bass Boost',
      'Playtime': '30 Hours with Case',
      'Bluetooth': 'v5.2 High Speed',
      'Noise Cancellation': '30dB Hybrid ANC'
    },
    isTrending: true,
    isNew: true,
    stock: 80,
  ),
  ProductModel(
    id: 'p4',
    title: 'এক্সক্লুসিভ কটন চেইক্স কাবলি পাঞ্জাবী',
    price: 1950.0,
    originalPrice: 2800.0,
    rating: 4.7,
    reviewCount: 64,
    images: [
      CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=800'),
    ],
    category: 'ফ্যাশন',
    colors: ['White', 'Navy Blue', 'Maroon'],
    sizes: ['M (38)', 'L (40)', 'XL (42)', 'XXL (44)'],
    description: 'আধুনিক কটন ফেব্রিক দিয়ে তৈরি স্টাইলিশ কাবলি কাটিং পাঞ্জাবী। গরম ও সব ঋতুতেই ব্যবহারের মতো আরামদায়ক।',
    specifications: {
      'Material': '100% Premium Organic Cotton',
      'Fit': 'Slim & Semi-Formal',
      'Care': 'Machine Washable'
    },
    isTrending: false,
    isNew: true,
    stock: 30,
  ),
  ProductModel(
    id: 'p5',
    title: 'স্মার্ট ডিজিটাল রাইস কুকার ২.৮ লিটার',
    price: 3200.0,
    originalPrice: 3900.0,
    rating: 4.5,
    reviewCount: 42,
    images: [
      CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1544233726-9f1d2b27be8b?w=800'),
    ],
    category: 'হোম অ্যাপ্লায়েন্স',
    colors: ['Silver Chrome'],
    sizes: ['2.8 Liter'],
    description: 'অটো ওয়ার্ম অপশন, নন-স্টিক ইনার পট এবং এনার্জি সেভিং টেকনোলজি। পরিবারিক ব্যবহারের জন্য সেরা পছন্দ।',
    specifications: {
      'Capacity': '2.8 Liters',
      'Power': '1000W High Power Efficient',
      'Inner Pot': 'Non-Stick Double Coating'
    },
    isTrending: false,
    isNew: false,
    stock: 18,
  ),
  ProductModel(
    id: 'p6',
    title: 'খাস সুগন্ধি প্রিমিয়াম বাসমতী চাল (৫ কেজি)',
    price: 780.0,
    originalPrice: 850.0,
    rating: 4.9,
    reviewCount: 310,
    images: [
      CloudinaryService.getOptimizedImageUrl('https://images.unsplash.com/photo-1586201375761-83865001e31c?w=800'),
    ],
    category: 'গ্রোসারি',
    colors: ['Default'],
    sizes: ['5 KG Pack'],
    description: '১০০% ভেজালমুক্ত, দীর্ঘদানা বিশিষ্ট অরিজিনাল অ্যারোমেটিক বাসমতী চাল। পোলাও, বিরিয়ানি ও বিশেষ রান্নার জন্য উপযুক্ত।',
    specifications: {
      'Weight': '5 KG Poly Pack',
      'Type': 'Long Grain Aromatic Basmati',
      'Grade': 'Premium Export Quality'
    },
    isTrending: true,
    isNew: false,
    stock: 150,
  ),
];
