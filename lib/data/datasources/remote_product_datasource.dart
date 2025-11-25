import 'package:dio/dio.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class RemoteProductDataSource {
  final DioClient dioClient;

  RemoteProductDataSource(this.dioClient);

  Future<List<ProductModel>> getProducts({String? categoryId}) async {
    try {
      final response = await dioClient.get('/products');
      final List<dynamic> data = response.data;

      List<ProductModel> products = data
          .map((json) => ProductModel.fromJson(json))
          .toList();

      if (categoryId != null) {
        products = products.where((p) => p.categoryId == categoryId).toList();
      }

      return products;
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch products');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<ProductModel> getProductById(String id) async {
    try {
      final response = await dioClient.get('/products/$id');
      return ProductModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch product');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await dioClient.get('/categories');
      final List<dynamic> data = response.data;
      return data.map((json) => CategoryModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch categories');
    } catch (e) {
      // Return empty list if categories endpoint fails
      return [];
    }
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final response = await dioClient.get('/products');
      final List<dynamic> data = response.data;
      final products = data.map((json) => ProductModel.fromJson(json)).toList();

      final searchLower = query.toLowerCase();
      return products
          .where(
            (product) =>
                product.name.toLowerCase().contains(searchLower) ||
                product.description.toLowerCase().contains(searchLower),
          )
          .toList();
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<List<ProductModel>> getFeaturedProducts() async {
    // Just return some products as featured
    return getProducts();
  }
}
