import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    required super.description,
    required super.price,
    super.discountPrice,
    required super.categoryId,
    required super.storeId,
    required super.imageUrl,
    super.images,
    required super.unit,
    required super.stock,
    super.rating,
    super.reviewCount,
    super.isAvailable,
    required super.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'].toString(),
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPrice: json['discountPrice'] != null
          ? (json['discountPrice'] as num).toDouble()
          : null,
      categoryId: (json['categoryId'] ?? json['category_id'])?.toString() ?? '',
      storeId: (json['storeId'] ?? json['store_id'])?.toString() ?? '1',
      imageUrl:
          json['imageUrl'] as String? ?? json['image_url'] as String? ?? '',
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      unit: json['unit'] as String? ?? 'unit',
      stock: json['stockQuantity'] as int? ?? json['stock'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount:
          json['reviewCount'] as int? ?? json['review_count'] as int? ?? 0,
      isAvailable:
          (json['stockQuantity'] as int? ?? json['stock'] as int? ?? 0) > 0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'category_id': categoryId,
      'store_id': storeId,
      'image_url': imageUrl,
      'images': images,
      'unit': unit,
      'stock': stock,
      'rating': rating,
      'review_count': reviewCount,
      'is_available': isAvailable,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }
}
