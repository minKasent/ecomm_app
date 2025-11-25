import 'package:equatable/equatable.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class LoadCart extends CartEvent {
  final String userId;

  const LoadCart(this.userId);

  @override
  List<Object?> get props => [userId];
}

class AddToCart extends CartEvent {
  final String userId;
  final String productId;
  final int quantity;

  const AddToCart({
    required this.userId,
    required this.productId,
    this.quantity = 1,
  });

  @override
  List<Object?> get props => [userId, productId, quantity];
}

class UpdateCartItem extends CartEvent {
  final String userId;
  final String cartItemId;
  final int quantity;

  const UpdateCartItem({
    required this.userId,
    required this.cartItemId,
    required this.quantity,
  });

  @override
  List<Object?> get props => [userId, cartItemId, quantity];
}

class RemoveFromCart extends CartEvent {
  final String userId;
  final String cartItemId;

  const RemoveFromCart({
    required this.userId,
    required this.cartItemId,
  });

  @override
  List<Object?> get props => [userId, cartItemId];
}

class ClearCart extends CartEvent {
  final String userId;

  const ClearCart(this.userId);

  @override
  List<Object?> get props => [userId];
}
