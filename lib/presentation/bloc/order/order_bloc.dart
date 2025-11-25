import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/logger.dart';
import '../../../domain/repositories/order_repository.dart';
import 'order_event.dart';
import 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository orderRepository;

  OrderBloc({required this.orderRepository}) : super(const OrderInitial()) {
    on<LoadUserOrders>(_onLoadUserOrders);
    on<CreateOrder>(_onCreateOrder);
    on<LoadOrderById>(_onLoadOrderById);
    on<CancelOrder>(_onCancelOrder);
  }

  Future<void> _onLoadUserOrders(
    LoadUserOrders event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());

    final result = await orderRepository.getUserOrders(event.userId);

    result.fold(
      (failure) {
        AppLogger.e('Failed to load orders: ${failure.message}');
        emit(OrderError(failure.message));
      },
      (orders) {
        if (orders.isEmpty) {
          emit(const OrderEmpty());
        } else {
          emit(OrdersLoaded(orders));
        }
      },
    );
  }

  Future<void> _onCreateOrder(
    CreateOrder event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());

    final result = await orderRepository.createOrder(
      userId: event.userId,
      items: event.items,
      deliveryAddress: event.deliveryAddress,
      phoneNumber: event.phoneNumber,
      notes: event.notes,
    );

    result.fold(
      (failure) {
        AppLogger.e('Failed to create order: ${failure.message}');
        emit(OrderError(failure.message));
      },
      (order) {
        AppLogger.i('Order created successfully: ${order.id}');
        emit(OrderCreated(order));
      },
    );
  }

  Future<void> _onLoadOrderById(
    LoadOrderById event,
    Emitter<OrderState> emit,
  ) async {
    emit(const OrderLoading());

    final result = await orderRepository.getOrderById(event.orderId);

    result.fold(
      (failure) {
        AppLogger.e('Failed to load order: ${failure.message}');
        emit(OrderError(failure.message));
      },
      (order) {
        emit(OrderDetailLoaded(order));
      },
    );
  }

  Future<void> _onCancelOrder(
    CancelOrder event,
    Emitter<OrderState> emit,
  ) async {
    final currentState = state;

    emit(const OrderLoading());

    final result = await orderRepository.cancelOrder(event.orderId);

    result.fold(
      (failure) {
        AppLogger.e('Failed to cancel order: ${failure.message}');
        emit(OrderError(failure.message));
        // Restore previous state
        if (currentState is OrdersLoaded) {
          emit(currentState);
        }
      },
      (_) {
        AppLogger.i('Order cancelled successfully');
        // Reload orders after cancellation
        if (currentState is OrdersLoaded && currentState.orders.isNotEmpty) {
          final userId = currentState.orders.first.userId;
          add(LoadUserOrders(userId));
        }
      },
    );
  }
}
