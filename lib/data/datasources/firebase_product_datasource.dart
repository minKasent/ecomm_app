import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/errors/exceptions.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class FirebaseProductDataSource {
  final FirebaseFirestore firestore;

  FirebaseProductDataSource(this.firestore);

  /// Get all products with optional filters
  Future<List<ProductModel>> getProducts({
    String? categoryId,
    String? storeId,
  }) async {
    try {
      Query query = firestore.collection('products');

      // Apply filters
      if (categoryId != null) {
        query = query.where('category_id', isEqualTo: categoryId);
      }
      if (storeId != null) {
        query = query.where('store_id', isEqualTo: storeId);
      }

      // Only get available products
      query = query.where('is_available', isEqualTo: true);

      final snapshot = await query.get();
      
      return snapshot.docs
          .map((doc) => ProductModel.fromJson({
                ...doc.data() as Map<String, dynamic>,
                'id': doc.id,
              }))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch products');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  /// Get product by ID
  Future<ProductModel> getProductById(String id) async {
    try {
      final doc = await firestore.collection('products').doc(id).get();

      if (!doc.exists) {
        throw ServerException('Product not found');
      }

      return ProductModel.fromJson({
        ...doc.data()!,
        'id': doc.id,
      });
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch product');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  /// Search products by name
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      // Note: This is a simple implementation
      // For better search, use Algolia or ElasticSearch
      final snapshot = await firestore
          .collection('products')
          .where('is_available', isEqualTo: true)
          .get();

      final products = snapshot.docs
          .map((doc) => ProductModel.fromJson({
                ...doc.data(),
                'id': doc.id,
              }))
          .toList();

      // Filter by name (case insensitive)
      final searchLower = query.toLowerCase();
      return products
          .where((product) =>
              product.name.toLowerCase().contains(searchLower) ||
              product.description.toLowerCase().contains(searchLower))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to search products');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  /// Get all categories
  Future<List<CategoryModel>> getCategories() async {
    try {
      final snapshot = await firestore
          .collection('categories')
          .orderBy('order')
          .get();

      return snapshot.docs
          .map((doc) => CategoryModel.fromJson({
                ...doc.data(),
                'id': doc.id,
              }))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch categories');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  /// Get featured products (with discounts or high ratings)
  Future<List<ProductModel>> getFeaturedProducts() async {
    try {
      final snapshot = await firestore
          .collection('products')
          .where('is_available', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(10)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromJson({
                ...doc.data(),
                'id': doc.id,
              }))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch featured products');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
