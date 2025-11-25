import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final String categoryId;
  final String storeId;
  final String imageUrl;
  final List<String> images;
  final String unit;
  final int stock;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final DateTime createdAt;

  const ProductEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.categoryId,
    required this.storeId,
    required this.imageUrl,
    this.images = const [],
    required this.unit,
    required this.stock,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isAvailable = true,
    required this.createdAt,
  });

  double get finalPrice => discountPrice ?? price;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  int get discountPercentage => hasDiscount 
      ? ((1 - (discountPrice! / price)) * 100).round() 
      : 0;

  @override
  List<Object?> get props => [
    id, name, description, price, discountPrice, categoryId, 
    storeId, imageUrl, images, unit, stock, rating, reviewCount, 
    isAvailable, createdAt,
  ];
}
