import 'package:equatable/equatable.dart';

class StoreEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String address;
  final double rating;
  final int reviewCount;
  final bool isOpen;
  final String openTime;
  final String closeTime;

  const StoreEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.address,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isOpen = true,
    this.openTime = '08:00',
    this.closeTime = '22:00',
  });

  @override
  List<Object?> get props => [
    id, name, description, imageUrl, address, 
    rating, reviewCount, isOpen, openTime, closeTime,
  ];
}
