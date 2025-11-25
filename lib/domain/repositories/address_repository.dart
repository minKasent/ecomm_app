import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/address_entity.dart';

abstract class AddressRepository {
  Future<Either<Failure, List<AddressEntity>>> getUserAddresses(String userId);
  Future<Either<Failure, AddressEntity>> addAddress(AddressEntity address);
  Future<Either<Failure, AddressEntity>> updateAddress(AddressEntity address);
  Future<Either<Failure, void>> deleteAddress(String addressId, String userId);
  Future<Either<Failure, void>> setDefaultAddress(
    String addressId,
    String userId,
  );
}
