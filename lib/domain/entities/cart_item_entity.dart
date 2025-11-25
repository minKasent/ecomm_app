import 'package:equatable/equatable.dart';
import 'product_entity.dart';

class CartItemEntity extends Equatable {
  final String id;
  final String userId;
  final ProductEntity product;
  final int quantity;
  final DateTime addedAt;

  const CartItemEntity({
    required this.id,
    required this.userId,
    required this.product,
    required this.quantity,
    required this.addedAt,
  });

  double get totalPrice => product.finalPrice * quantity;

  CartItemEntity copyWith({
    String? id,
    String? userId,
    ProductEntity? product,
    int? quantity,
    DateTime? addedAt,
  }) {
    return CartItemEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  List<Object?> get props => [id, userId, product, quantity, addedAt];
}
