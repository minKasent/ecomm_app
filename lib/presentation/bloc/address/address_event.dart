import 'package:equatable/equatable.dart';
import '../../../domain/entities/address_entity.dart';

abstract class AddressEvent extends Equatable {
  const AddressEvent();

  @override
  List<Object?> get props => [];
}

class LoadAddresses extends AddressEvent {
  final String userId;

  const LoadAddresses(this.userId);

  @override
  List<Object?> get props => [userId];
}

class AddAddress extends AddressEvent {
  final AddressEntity address;

  const AddAddress(this.address);

  @override
  List<Object?> get props => [address];
}

class UpdateAddress extends AddressEvent {
  final AddressEntity address;

  const UpdateAddress(this.address);

  @override
  List<Object?> get props => [address];
}

class DeleteAddress extends AddressEvent {
  final String addressId;
  final String userId;

  const DeleteAddress(this.addressId, this.userId);

  @override
  List<Object?> get props => [addressId, userId];
}

class SetDefaultAddress extends AddressEvent {
  final String addressId;
  final String userId;

  const SetDefaultAddress(this.addressId, this.userId);

  @override
  List<Object?> get props => [addressId, userId];
}
