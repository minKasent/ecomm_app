import 'package:dartz/dartz.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/remote_cart_datasource.dart';

class CartRepositoryImpl implements CartRepository {
  final RemoteCartDataSource dataSource;

  CartRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, List<CartItemEntity>>> getCartItems(
    String userId,
  ) async {
    try {
      final cartItems = await dataSource.getCart();
      return Right(cartItems);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> addToCart(
    String userId,
    String productId,
    int quantity,
  ) async {
    try {
      await dataSource.addToCart(productId, quantity);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateCartItem(
    String userId,
    String cartItemId,
    int quantity,
  ) async {
    try {
      await dataSource.updateCartItemQuantity(cartItemId, quantity);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> removeFromCart(
    String userId,
    String cartItemId,
  ) async {
    try {
      await dataSource.removeFromCart(cartItemId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> clearCart(String userId) async {
    try {
      await dataSource.clearCart();
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }
}
