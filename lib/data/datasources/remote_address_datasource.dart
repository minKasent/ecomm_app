import 'package:dio/dio.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/address_model.dart';

class RemoteAddressDataSource {
  final DioClient dioClient;

  RemoteAddressDataSource(this.dioClient);

  Future<List<AddressModel>> getUserAddresses(String userId) async {
    try {
      final response = await dioClient.get('/addresses');
      final List<dynamic> data = response.data;
      return data.map((json) => AddressModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch addresses');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<AddressModel> addAddress(AddressModel address) async {
    try {
      final response = await dioClient.post(
        '/addresses',
        data: {
          'name': address.name,
          'phone': address.phone,
          'street': address.street,
          'city': address.city,
          'state': address.state,
          'zipCode': address.zipCode,
          'isDefault': address.isDefault,
        },
      );
      return AddressModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to add address');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<AddressModel> updateAddress(AddressModel address) async {
    try {
      final response = await dioClient.put(
        '/addresses/${address.id}',
        data: {
          'name': address.name,
          'phone': address.phone,
          'street': address.street,
          'city': address.city,
          'state': address.state,
          'zipCode': address.zipCode,
          'isDefault': address.isDefault,
        },
      );
      return AddressModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to update address');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> deleteAddress(String addressId, String userId) async {
    try {
      await dioClient.delete('/addresses/$addressId');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to delete address');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> setDefaultAddress(String addressId, String userId) async {
    try {
      await dioClient.put('/addresses/$addressId/default');
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to set default address');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
