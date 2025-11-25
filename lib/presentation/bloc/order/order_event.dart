import 'package:equatable/equatable.dart';
import '../../../domain/entities/order_entity.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserOrders extends OrderEvent {
  final String userId;

  const LoadUserOrders(this.userId);

  @override
  List<Object?> get props => [userId];
}

class CreateOrder extends OrderEvent {
  final String userId;
  final List<OrderItemEntity> items;
  final String deliveryAddress;
  final String? phoneNumber;
  final String? notes;

  const CreateOrder({
    required this.userId,
    required this.items,
    required this.deliveryAddress,
    this.phoneNumber,
    this.notes,
  });

  @override
  List<Object?> get props => [
    userId,
    items,
    deliveryAddress,
    phoneNumber,
    notes,
  ];
}

class LoadOrderById extends OrderEvent {
  final String orderId;

  const LoadOrderById(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class CancelOrder extends OrderEvent {
  final String orderId;

  const CancelOrder(this.orderId);

  @override
  List<Object?> get props => [orderId];
}
