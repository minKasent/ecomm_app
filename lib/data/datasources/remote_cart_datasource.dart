import 'package:dio/dio.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/cart_item_model.dart';

class RemoteCartDataSource {
  final DioClient dioClient;

  RemoteCartDataSource(this.dioClient);

  Future<List<CartItemModel>> getCart() async {
    try {
      final response = await dioClient.get('/cart');
      final data = response.data;
      if (data['items'] != null) {
        return (data['items'] as List)
            .map((item) => CartItemModel.fromJson(item))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch cart');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> addToCart(String productId, int quantity) async {
    try {
      await dioClient.post(
        '/cart/add',
        data: {
          'productId': int.parse(productId), // Backend expects Long
          'quantity': quantity,
        },
      );
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to add to cart');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> removeFromCart(String cartItemId) async {
    try {
      await dioClient.delete('/cart/remove/$cartItemId');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to remove from cart');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> updateCartItemQuantity(String cartItemId, int quantity) async {
    try {
      await dioClient.put(
        '/cart/update/$cartItemId',
        data: {'quantity': quantity},
      );
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to update cart item');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> clearCart() async {
    try {
      await dioClient.delete('/cart/clear');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to clear cart');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
