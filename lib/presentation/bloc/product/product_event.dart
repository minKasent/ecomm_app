import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

class LoadProducts extends ProductEvent {
  final String? categoryId;
  final String? storeId;

  const LoadProducts({this.categoryId, this.storeId});

  @override
  List<Object?> get props => [categoryId, storeId];
}

class LoadProductById extends ProductEvent {
  final String productId;

  const LoadProductById(this.productId);

  @override
  List<Object?> get props => [productId];
}

class SearchProducts extends ProductEvent {
  final String query;

  const SearchProducts(this.query);

  @override
  List<Object?> get props => [query];
}

class LoadCategories extends ProductEvent {
  const LoadCategories();
}

class LoadFeaturedProducts extends ProductEvent {
  const LoadFeaturedProducts();
}

class RefreshProducts extends ProductEvent {
  const RefreshProducts();
}
