import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/errors/exceptions.dart';
import '../models/order_model.dart';

class FirebaseOrderDataSource {
  final FirebaseFirestore firestore;

  FirebaseOrderDataSource(this.firestore);

  /// Tạo order mới
  Future<OrderModel> createOrder({
    required String userId,
    required List<OrderItemModel> items,
    required String deliveryAddress,
    String? notes,
  }) async {
    try {
      // Tính toán giá
      final subtotal = items.fold(0.0, (sum, item) => sum + item.total);
      const deliveryFee = 5.0;
      final total = subtotal + deliveryFee;

      final orderData = {
        'user_id': userId,
        'items': items.map((item) => item.toJson()).toList(),
        'subtotal': subtotal,
        'delivery_fee': deliveryFee,
        'total': total,
        'status': 'pending',
        'delivery_address': deliveryAddress,
        'notes': notes,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      };

      final docRef = await firestore.collection('orders').add(orderData);

      // Fetch lại document để có timestamp chính xác
      final doc = await docRef.get();

      return OrderModel.fromFirestore(doc.data()!, doc.id);
    } on FirebaseException catch (e) {
      throw ServerException('Failed to create order: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error creating order: $e');
    }
  }

  /// Lấy tất cả orders của user
  Future<List<OrderModel>> getUserOrders(String userId) async {
    try {
      final querySnapshot = await firestore
          .collection('orders')
          .where('user_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException('Failed to fetch orders: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error fetching orders: $e');
    }
  }

  /// Lấy order theo ID
  Future<OrderModel> getOrderById(String orderId) async {
    try {
      final doc = await firestore.collection('orders').doc(orderId).get();

      if (!doc.exists) {
        throw ServerException('Order not found');
      }

      return OrderModel.fromFirestore(doc.data()!, doc.id);
    } on FirebaseException catch (e) {
      throw ServerException('Failed to fetch order: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error fetching order: $e');
    }
  }

  /// Hủy order
  Future<void> cancelOrder(String orderId) async {
    try {
      await firestore.collection('orders').doc(orderId).update({
        'status': 'cancelled',
        'updated_at': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw ServerException('Failed to cancel order: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error cancelling order: $e');
    }
  }
}
