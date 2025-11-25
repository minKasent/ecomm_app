import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'firebase_options.dart';
import 'injection_container.dart' as di;
import 'core/constants/app_theme.dart';
import 'core/utils/logger.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/auth/auth_event.dart';
import 'presentation/bloc/cart/cart_bloc.dart';
import 'presentation/bloc/order/order_bloc.dart';
import 'presentation/bloc/product/product_bloc.dart';
import 'presentation/bloc/notification/notification_bloc.dart';
import 'presentation/pages/splash_page.dart';
import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/auth/register_page.dart';
import 'presentation/pages/home/home_page.dart';
import 'presentation/pages/products/product_list_page.dart';
import 'presentation/pages/cart/cart_page.dart';
import 'presentation/pages/orders/orders_page.dart';
import 'presentation/pages/profile/profile_page.dart';
import 'presentation/pages/notification/notification_page.dart';
import 'presentation/bloc/address/address_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppLogger.i('🔥 Firebase initialized successfully');

    // Initialize Dependency Injection
    await di.init();
    AppLogger.i('💉 Dependency Injection initialized');
  } catch (e, stackTrace) {
    AppLogger.e('Failed to initialize app', e, stackTrace);
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => di.sl<AuthBloc>()..add(const CheckAuthStatus()),
        ),
        BlocProvider<ProductBloc>(create: (context) => di.sl<ProductBloc>()),
        BlocProvider<CartBloc>(create: (context) => di.sl<CartBloc>()),
        BlocProvider<OrderBloc>(create: (context) => di.sl<OrderBloc>()),
        BlocProvider<AddressBloc>(create: (context) => di.sl<AddressBloc>()),
        BlocProvider<NotificationBloc>(
          create: (context) => di.sl<NotificationBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'GroceryMart',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashPage(),
        routes: {
          '/login': (context) => const LoginPage(),
          '/register': (context) => const RegisterPage(),
          '/home': (context) => const HomePage(),
          '/products': (context) => const ProductListPage(),
          '/cart': (context) => const CartPage(),
          '/orders': (context) => const OrdersPage(),
          '/profile': (context) => const ProfilePage(),
          '/notifications': (context) => const NotificationPage(),
        },
      ),
    );
  }
}
