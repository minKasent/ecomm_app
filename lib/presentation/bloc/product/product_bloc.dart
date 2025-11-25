import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/product_repository.dart';
import '../../../domain/entities/category_entity.dart';
import '../../../core/utils/logger.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository productRepository;
  List<CategoryEntity> _categories = [];

  ProductBloc({required this.productRepository})
    : super(const ProductInitial()) {
    on<LoadProducts>(_onLoadProducts);
    on<LoadProductById>(_onLoadProductById);
    on<SearchProducts>(_onSearchProducts);
    on<LoadCategories>(_onLoadCategories);
    on<LoadFeaturedProducts>(_onLoadFeaturedProducts);
    on<RefreshProducts>(_onRefreshProducts);
  }

  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());

    AppLogger.i(
      'Loading products - Category: ${event.categoryId}, Store: ${event.storeId}',
    );

    // Load categories if empty
    if (_categories.isEmpty) {
      final categoriesResult = await productRepository.getCategories();
      categoriesResult.fold(
        (failure) =>
            AppLogger.e('Failed to load categories: ${failure.message}'),
        (categories) => _categories = categories,
      );
    }

    final result = await productRepository.getProducts(
      categoryId: event.categoryId,
      storeId: event.storeId,
    );

    result.fold(
      (failure) {
        AppLogger.e('Failed to load products: ${failure.message}');
        emit(ProductError(failure.message));
      },
      (products) {
        AppLogger.i('Loaded ${products.length} products');
        if (products.isEmpty) {
          emit(const ProductEmpty());
        } else {
          emit(ProductsLoaded(products: products, categories: _categories));
        }
      },
    );
  }

  Future<void> _onLoadProductById(
    LoadProductById event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());

    AppLogger.i('Loading product: ${event.productId}');

    final result = await productRepository.getProductById(event.productId);

    result.fold(
      (failure) {
        AppLogger.e('Failed to load product: ${failure.message}');
        emit(ProductError(failure.message));
      },
      (product) {
        AppLogger.i('Product loaded: ${product.name}');
        emit(ProductDetailLoaded(product));
      },
    );
  }

  Future<void> _onSearchProducts(
    SearchProducts event,
    Emitter<ProductState> emit,
  ) async {
    if (event.query.isEmpty) {
      add(const LoadProducts());
      return;
    }

    emit(const ProductLoading());

    AppLogger.i('Searching products: ${event.query}');

    final result = await productRepository.searchProducts(event.query);

    result.fold(
      (failure) {
        AppLogger.e('Search failed: ${failure.message}');
        emit(ProductError(failure.message));
      },
      (products) {
        AppLogger.i('Found ${products.length} products');
        if (products.isEmpty) {
          emit(const ProductEmpty());
        } else {
          emit(ProductsLoaded(products: products, categories: _categories));
        }
      },
    );
  }

  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<ProductState> emit,
  ) async {
    AppLogger.i('Loading categories');

    final result = await productRepository.getCategories();

    result.fold(
      (failure) {
        AppLogger.e('Failed to load categories: ${failure.message}');
        emit(ProductError(failure.message));
      },
      (categories) {
        AppLogger.i('Loaded ${categories.length} categories');
        _categories = categories;
        emit(CategoriesLoaded(categories));
      },
    );
  }

  Future<void> _onLoadFeaturedProducts(
    LoadFeaturedProducts event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());

    AppLogger.i('Loading featured products');

    final result = await productRepository.getFeaturedProducts();

    result.fold(
      (failure) {
        AppLogger.e('Failed to load featured products: ${failure.message}');
        emit(ProductError(failure.message));
      },
      (products) {
        AppLogger.i('Loaded ${products.length} featured products');
        if (products.isEmpty) {
          emit(const ProductEmpty());
        } else {
          emit(ProductsLoaded(products: products, categories: _categories));
        }
      },
    );
  }

  Future<void> _onRefreshProducts(
    RefreshProducts event,
    Emitter<ProductState> emit,
  ) async {
    AppLogger.i('Refreshing products');
    add(const LoadProducts());
  }
}
