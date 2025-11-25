import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/errors/exceptions.dart';
import '../models/address_model.dart';

class FirebaseAddressDataSource {
  final FirebaseFirestore firestore;

  FirebaseAddressDataSource(this.firestore);

  Future<List<AddressModel>> getUserAddresses(String userId) async {
    try {
      final snapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .get();

      return snapshot.docs
          .map((doc) => AddressModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<AddressModel> addAddress(AddressModel address) async {
    try {
      final docRef = firestore
          .collection('users')
          .doc(address.userId)
          .collection('addresses')
          .doc();

      final newAddress = AddressModel(
        id: docRef.id,
        userId: address.userId,
        name: address.name,
        phone: address.phone,
        street: address.street,
        city: address.city,
        state: address.state,
        zipCode: address.zipCode,
        isDefault: address.isDefault,
      );

      await docRef.set(newAddress.toJson());

      // If this is the default address, update others
      if (address.isDefault) {
        await _updateOtherAddressesAsNonDefault(address.userId, docRef.id);
      }

      return newAddress;
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<AddressModel> updateAddress(AddressModel address) async {
    try {
      await firestore
          .collection('users')
          .doc(address.userId)
          .collection('addresses')
          .doc(address.id)
          .update(address.toJson());

      // If this is the default address, update others
      if (address.isDefault) {
        await _updateOtherAddressesAsNonDefault(address.userId, address.id);
      }

      return address;
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> deleteAddress(String addressId, String userId) async {
    try {
      await firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .doc(addressId)
          .delete();
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> setDefaultAddress(String addressId, String userId) async {
    try {
      final batch = firestore.batch();

      // Get all addresses
      final snapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .get();

      for (var doc in snapshot.docs) {
        if (doc.id == addressId) {
          batch.update(doc.reference, {'is_default': true});
        } else {
          batch.update(doc.reference, {'is_default': false});
        }
      }

      await batch.commit();
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> _updateOtherAddressesAsNonDefault(
    String userId,
    String currentAddressId,
  ) async {
    final snapshot = await firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .where(FieldPath.documentId, isNotEqualTo: currentAddressId)
        .get();

    final batch = firestore.batch();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'is_default': false});
    }
    await batch.commit();
  }
}
