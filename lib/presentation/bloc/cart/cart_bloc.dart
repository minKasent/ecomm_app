import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/logger.dart';
import '../../../domain/repositories/cart_repository.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository cartRepository;

  CartBloc({required this.cartRepository}) : super(const CartInitial()) {
    on<LoadCart>(_onLoadCart);
    on<AddToCart>(_onAddToCart);
    on<UpdateCartItem>(_onUpdateCartItem);
    on<RemoveFromCart>(_onRemoveFromCart);
    on<ClearCart>(_onClearCart);
  }

  Future<void> _onLoadCart(LoadCart event, Emitter<CartState> emit) async {
    emit(const CartLoading());

    final result = await cartRepository.getCartItems(event.userId);

    result.fold(
      (failure) {
        AppLogger.e('Failed to load cart: ${failure.message}');
        emit(CartError(failure.message));
      },
      (cartItems) {
        if (cartItems.isEmpty) {
          emit(const CartEmpty());
        } else {
          final totalAmount = cartItems.fold(
            0.0,
            (sum, item) => sum + item.totalPrice,
          );
          emit(CartLoaded(items: cartItems, totalAmount: totalAmount));
        }
      },
    );
  }

  Future<void> _onAddToCart(AddToCart event, Emitter<CartState> emit) async {
    final currentState = state;

    // Show loading state
    emit(const CartLoading());

    final result = await cartRepository.addToCart(
      event.userId,
      event.productId,
      event.quantity,
    );

    result.fold(
      (failure) {
        AppLogger.e('Failed to add to cart: ${failure.message}');
        emit(CartError(failure.message));
        // Restore previous state after showing error
        if (currentState is CartLoaded) {
          emit(currentState);
        }
      },
      (_) {
        AppLogger.i('Product added to cart successfully');
        // Reload cart to get updated data
        add(LoadCart(event.userId));
      },
    );
  }

  Future<void> _onUpdateCartItem(
      UpdateCartItem event, Emitter<CartState> emit) async {
    final currentState = state;

    emit(const CartLoading());

    final result = await cartRepository.updateCartItem(
      event.userId,
      event.cartItemId,
      event.quantity,
    );

    result.fold(
      (failure) {
        AppLogger.e('Failed to update cart item: ${failure.message}');
        emit(CartError(failure.message));
        // Restore previous state
        if (currentState is CartLoaded) {
          emit(currentState);
        }
      },
      (_) {
        AppLogger.i('Cart item updated successfully');
        // Reload cart
        add(LoadCart(event.userId));
      },
    );
  }

  Future<void> _onRemoveFromCart(
      RemoveFromCart event, Emitter<CartState> emit) async {
    final currentState = state;

    emit(const CartLoading());

    final result = await cartRepository.removeFromCart(
      event.userId,
      event.cartItemId,
    );

    result.fold(
      (failure) {
        AppLogger.e('Failed to remove from cart: ${failure.message}');
        emit(CartError(failure.message));
        // Restore previous state
        if (currentState is CartLoaded) {
          emit(currentState);
        }
      },
      (_) {
        AppLogger.i('Item removed from cart');
        // Reload cart
        add(LoadCart(event.userId));
      },
    );
  }

  Future<void> _onClearCart(ClearCart event, Emitter<CartState> emit) async {
    emit(const CartLoading());

    final result = await cartRepository.clearCart(event.userId);

    result.fold(
      (failure) {
        AppLogger.e('Failed to clear cart: ${failure.message}');
        emit(CartError(failure.message));
      },
      (_) {
        AppLogger.i('Cart cleared successfully');
        emit(const CartEmpty());
      },
    );
  }
}
