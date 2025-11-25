import 'package:dio/dio.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/order_model.dart';

class RemoteOrderDataSource {
  final DioClient dioClient;

  RemoteOrderDataSource(this.dioClient);

  Future<List<OrderModel>> getOrders() async {
    try {
      final response = await dioClient.get('/orders');
      return (response.data as List)
          .map((item) => OrderModel.fromJson(item))
          .toList();
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch orders');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<OrderModel> placeOrder({
    String? deliveryAddress,
    String? phoneNumber,
    String? notes,
  }) async {
    try {
      final response = await dioClient.post(
        '/orders',
        data: {
          'deliveryAddress': deliveryAddress ?? '',
          'phoneNumber': phoneNumber ?? '',
          'notes': notes,
        },
      );
      return OrderModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to place order');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<OrderModel> getOrderById(String orderId) async {
    try {
      final response = await dioClient.get('/orders/$orderId');
      return OrderModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch order');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<OrderModel> cancelOrder(String orderId) async {
    try {
      final response = await dioClient.post('/orders/$orderId/cancel');
      return OrderModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to cancel order');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
