import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/order_entity.dart';

abstract class OrderRepository {
  Future<Either<Failure, OrderEntity>> createOrder({
    required String userId,
    required List<OrderItemEntity> items,
    required String deliveryAddress,
    String? phoneNumber,
    String? notes,
  });
  Future<Either<Failure, List<OrderEntity>>> getUserOrders(String userId);
  Future<Either<Failure, OrderEntity>> getOrderById(String orderId);
  Future<Either<Failure, void>> cancelOrder(String orderId);
}
