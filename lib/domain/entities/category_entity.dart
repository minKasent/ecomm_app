import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final String icon;
  final String? imageUrl;
  final int order;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.icon,
    this.imageUrl,
    required this.order,
  });

  @override
  List<Object?> get props => [id, name, icon, imageUrl, order];
}
