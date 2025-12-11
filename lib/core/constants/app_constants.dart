class AppConstants {
  // App Info
  static const String appName = 'GroceryMart';
  static const String appVersion = '1.0.0';

  // API (will be used if using custom backend)
  // Use 10.0.2.2 for Android Emulator, real IP for physical device
  static const String baseUrl = 'http://192.168.137.201:8080/api/v1';
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String categoriesCollection = 'categories';
  static const String storesCollection = 'stores';
  static const String ordersCollection = 'orders';
  static const String cartCollection = 'cart';
  static const String reviewsCollection = 'reviews';

  // Storage Keys
  static const String userIdKey = 'user_id';
  static const String userTokenKey = 'user_token';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';

  // Pagination
  static const int pageSize = 20;
  static const int maxCacheAge = 3600; // 1 hour in seconds

  // Order Status
  static const String orderPending = 'pending';
  static const String orderProcessing = 'processing';
  static const String orderShipping = 'shipping';
  static const String orderDelivered = 'delivered';
  static const String orderCancelled = 'cancelled';
}
