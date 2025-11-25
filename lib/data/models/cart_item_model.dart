import '../../domain/entities/cart_item_entity.dart';
import 'product_model.dart';

class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required super.id,
    required super.userId,
    required super.product,
    required super.quantity,
    required super.addedAt,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final price = (json['price'] as num?)?.toDouble() ?? 0.0;

    return CartItemModel(
      id: json['id'].toString(),
      userId: '', // Backend DTO doesn't return userId in item
      product: ProductModel(
        id: json['productId'].toString(),
        name: json['productName'] ?? '',
        description: '',
        price: price,
        categoryId: '',
        storeId: '1',
        imageUrl: json['productImageUrl'] ?? '',
        unit: 'unit',
        stock: 100, // Assume available since it's in cart
        createdAt: DateTime.now(),
      ),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      addedAt: DateTime.now(),
    );
  }

  factory CartItemModel.fromFirestore(
    Map<String, dynamic> data,
    String id,
    ProductModel product,
  ) {
    return CartItemModel(
      id: id,
      userId: data['user_id'] as String,
      product: product,
      quantity: (data['quantity'] as num).toInt(),
      addedAt: data['added_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              (data['added_at'] as num).toInt() * 1000,
            )
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'user_id': userId,
      'product_id': product.id,
      'quantity': quantity,
      'added_at': addedAt.millisecondsSinceEpoch ~/ 1000,
    };
  }
}
