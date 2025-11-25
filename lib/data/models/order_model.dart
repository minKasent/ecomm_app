import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/order_entity.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.productId,
    required super.productName,
    required super.productImage,
    required super.price,
    required super.quantity,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: (json['productId'] ?? json['product_id']).toString(),
      productName:
          json['productName'] as String? ??
          json['product_name'] as String? ??
          '',
      productImage:
          json['productImageUrl'] as String? ??
          json['product_image'] as String? ??
          '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'product_image': productImage,
      'price': price,
      'quantity': quantity,
    };
  }
}

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.userId,
    required super.items,
    required super.subtotal,
    super.deliveryFee,
    required super.total,
    required super.status,
    required super.deliveryAddress,
    super.phoneNumber,
    super.notes,
    required super.createdAt,
    super.updatedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final itemsList =
        (json['items'] as List<dynamic>?)
            ?.map(
              (item) => OrderItemModel.fromJson(item as Map<String, dynamic>),
            )
            .toList() ??
        [];

    final totalAmount = (json['totalAmount'] as num?)?.toDouble() ?? 0.0;
    final deliveryFee = (json['deliveryFee'] as num?)?.toDouble() ?? 5.0;
    final subtotal = totalAmount - deliveryFee;

    // Map backend status to mobile format
    String status = (json['status'] as String? ?? 'PENDING').toLowerCase();

    return OrderModel(
      id: json['id'].toString(),
      userId: json['userId']?.toString() ?? json['user_id'] as String? ?? '',
      items: itemsList,
      subtotal: subtotal > 0 ? subtotal : totalAmount,
      deliveryFee: deliveryFee,
      total: totalAmount,
      status: status,
      deliveryAddress:
          json['deliveryAddress'] as String? ??
          json['delivery_address'] as String? ??
          '',
      phoneNumber:
          json['phoneNumber'] as String? ?? json['phone_number'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['orderDate'] != null
          ? DateTime.parse(json['orderDate'].toString())
          : DateTime.now(),
      updatedAt: null,
    );
  }

  factory OrderModel.fromFirestore(Map<String, dynamic> json, String id) {
    final itemsList =
        (json['items'] as List<dynamic>?)
            ?.map(
              (item) => OrderItemModel.fromJson(item as Map<String, dynamic>),
            )
            .toList() ??
        [];

    return OrderModel(
      id: id,
      userId: json['user_id'] as String? ?? '',
      items: itemsList,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 5.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'pending',
      deliveryAddress: json['delivery_address'] as String? ?? '',
      phoneNumber: json['phone_number'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? (json['created_at'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? (json['updated_at'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'items': items.map((item) => (item as OrderItemModel).toJson()).toList(),
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'total': total,
      'status': status,
      'delivery_address': deliveryAddress,
      'phone_number': phoneNumber,
      'notes': notes,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}
