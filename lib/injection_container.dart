import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Network
import 'core/network/dio_client.dart';

// Data Sources
import 'data/datasources/remote_auth_datasource.dart';
import 'data/datasources/remote_cart_datasource.dart';
import 'data/datasources/remote_order_datasource.dart';
import 'data/datasources/remote_product_datasource.dart';
import 'data/datasources/remote_address_datasource.dart';
import 'data/datasources/remote_notification_datasource.dart';

// Repositories
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/cart_repository_impl.dart';
import 'data/repositories/order_repository_impl.dart';
import 'data/repositories/product_repository_impl.dart';
import 'data/repositories/address_repository_impl.dart';
import 'data/repositories/notification_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/cart_repository.dart';
import 'domain/repositories/order_repository.dart';
import 'domain/repositories/product_repository.dart';
import 'domain/repositories/address_repository.dart';
import 'domain/repositories/notification_repository.dart';

// BLoCs
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/cart/cart_bloc.dart';
import 'presentation/bloc/order/order_bloc.dart';
import 'presentation/bloc/product/product_bloc.dart';
import 'presentation/bloc/address/address_bloc.dart';
import 'presentation/bloc/notification/notification_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // Network
  sl.registerLazySingleton(() => DioClient(sl()));

  // Firebase instances (keep for backward compatibility)
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  //! Features - Auth
  // Bloc
  sl.registerFactory(() => AuthBloc(authRepository: sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));

  // Data sources
  sl.registerLazySingleton(() => RemoteAuthDataSource(sl(), sl()));

  //! Features - Product
  // Bloc
  sl.registerFactory(() => ProductBloc(productRepository: sl()));

  // Repository
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(sl()),
  );

  // Data sources
  sl.registerLazySingleton(() => RemoteProductDataSource(sl()));

  //! Features - Cart
  // Bloc
  sl.registerFactory(() => CartBloc(cartRepository: sl()));

  // Repository
  sl.registerLazySingleton<CartRepository>(() => CartRepositoryImpl(sl()));

  // Data sources
  sl.registerLazySingleton(() => RemoteCartDataSource(sl()));

  //! Features - Order
  // Bloc
  sl.registerFactory(() => OrderBloc(orderRepository: sl()));

  // Repository
  sl.registerLazySingleton<OrderRepository>(() => OrderRepositoryImpl(sl()));

  // Data sources
  sl.registerLazySingleton(() => RemoteOrderDataSource(sl()));

  //! Features - Address
  // Bloc
  sl.registerFactory(() => AddressBloc(addressRepository: sl()));

  // Repository
  sl.registerLazySingleton<AddressRepository>(
    () => AddressRepositoryImpl(sl()),
  );

  // Data sources
  sl.registerLazySingleton(() => RemoteAddressDataSource(sl()));

  //! Features - Notification
  // Bloc
  sl.registerFactory(() => NotificationBloc(notificationRepository: sl()));

  // Repository
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(sl()),
  );

  // Data sources
  sl.registerLazySingleton(() => RemoteNotificationDataSource(sl()));
}
