import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/cart_item_entity.dart';

abstract class CartRepository {
  Future<Either<Failure, List<CartItemEntity>>> getCartItems(String userId);
  Future<Either<Failure, void>> addToCart(String userId, String productId, int quantity);
  Future<Either<Failure, void>> updateCartItem(String userId, String cartItemId, int quantity);
  Future<Either<Failure, void>> removeFromCart(String userId, String cartItemId);
  Future<Either<Failure, void>> clearCart(String userId);
}
