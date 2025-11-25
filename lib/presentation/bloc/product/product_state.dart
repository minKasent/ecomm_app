import 'package:equatable/equatable.dart';
import '../../../domain/entities/product_entity.dart';
import '../../../domain/entities/category_entity.dart';

abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {
  const ProductInitial();
}

class ProductLoading extends ProductState {
  const ProductLoading();
}

class ProductsLoaded extends ProductState {
  final List<ProductEntity> products;
  final List<CategoryEntity> categories;

  const ProductsLoaded({
    required this.products,
    this.categories = const [],
  });

  @override
  List<Object?> get props => [products, categories];
}

class ProductDetailLoaded extends ProductState {
  final ProductEntity product;

  const ProductDetailLoaded(this.product);

  @override
  List<Object?> get props => [product];
}

class CategoriesLoaded extends ProductState {
  final List<CategoryEntity> categories;

  const CategoriesLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

class ProductError extends ProductState {
  final String message;

  const ProductError(this.message);

  @override
  List<Object?> get props => [message];
}

class ProductEmpty extends ProductState {
  const ProductEmpty();
}
