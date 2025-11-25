import '../../domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.icon,
    super.imageUrl,
    required super.order,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    // Map icon from category name if not provided
    String icon =
        json['icon'] as String? ??
        _getIconFromName(json['name'] as String? ?? '');

    return CategoryModel(
      id: json['id'].toString(),
      name: json['name'] as String? ?? '',
      icon: icon,
      imageUrl: json['imageUrl'] as String? ?? json['image_url'] as String?,
      order: json['order'] as int? ?? 0,
    );
  }

  static String _getIconFromName(String name) {
    final nameLower = name.toLowerCase();
    if (nameLower.contains('fruit') || nameLower.contains('vegetable'))
      return '🥬';
    if (nameLower.contains('dairy') || nameLower.contains('milk')) return '🥛';
    if (nameLower.contains('meat') || nameLower.contains('fish')) return '🥩';
    if (nameLower.contains('bakery') || nameLower.contains('bread'))
      return '🍞';
    if (nameLower.contains('beverage') || nameLower.contains('drink'))
      return '🥤';
    if (nameLower.contains('snack')) return '🍿';
    if (nameLower.contains('frozen')) return '🧊';
    if (nameLower.contains('personal') || nameLower.contains('care'))
      return '🧴';
    if (nameLower.contains('household') || nameLower.contains('cleaning'))
      return '🧹';
    return '🛒';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'image_url': imageUrl,
      'order': order,
    };
  }
}
