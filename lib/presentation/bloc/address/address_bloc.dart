import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/address_repository.dart';
import '../../../core/utils/logger.dart';
import 'address_event.dart';
import 'address_state.dart';

class AddressBloc extends Bloc<AddressEvent, AddressState> {
  final AddressRepository addressRepository;

  AddressBloc({required this.addressRepository})
    : super(const AddressInitial()) {
    on<LoadAddresses>(_onLoadAddresses);
    on<AddAddress>(_onAddAddress);
    on<UpdateAddress>(_onUpdateAddress);
    on<DeleteAddress>(_onDeleteAddress);
    on<SetDefaultAddress>(_onSetDefaultAddress);
  }

  Future<void> _onLoadAddresses(
    LoadAddresses event,
    Emitter<AddressState> emit,
  ) async {
    emit(const AddressLoading());

    final result = await addressRepository.getUserAddresses(event.userId);

    result.fold(
      (failure) {
        AppLogger.e('Failed to load addresses: ${failure.message}');
        emit(AddressError(failure.message));
      },
      (addresses) {
        emit(AddressesLoaded(addresses));
      },
    );
  }

  Future<void> _onAddAddress(
    AddAddress event,
    Emitter<AddressState> emit,
  ) async {
    emit(const AddressLoading());

    final result = await addressRepository.addAddress(event.address);

    result.fold(
      (failure) {
        AppLogger.e('Failed to add address: ${failure.message}');
        emit(AddressError(failure.message));
      },
      (address) {
        emit(const AddressOperationSuccess('Address added successfully'));
        add(LoadAddresses(event.address.userId));
      },
    );
  }

  Future<void> _onUpdateAddress(
    UpdateAddress event,
    Emitter<AddressState> emit,
  ) async {
    emit(const AddressLoading());

    final result = await addressRepository.updateAddress(event.address);

    result.fold(
      (failure) {
        AppLogger.e('Failed to update address: ${failure.message}');
        emit(AddressError(failure.message));
      },
      (address) {
        emit(const AddressOperationSuccess('Address updated successfully'));
        add(LoadAddresses(event.address.userId));
      },
    );
  }

  Future<void> _onDeleteAddress(
    DeleteAddress event,
    Emitter<AddressState> emit,
  ) async {
    emit(const AddressLoading());

    final result = await addressRepository.deleteAddress(
      event.addressId,
      event.userId,
    );

    result.fold(
      (failure) {
        AppLogger.e('Failed to delete address: ${failure.message}');
        emit(AddressError(failure.message));
      },
      (_) {
        emit(const AddressOperationSuccess('Address deleted successfully'));
        add(LoadAddresses(event.userId));
      },
    );
  }

  Future<void> _onSetDefaultAddress(
    SetDefaultAddress event,
    Emitter<AddressState> emit,
  ) async {
    emit(const AddressLoading());

    final result = await addressRepository.setDefaultAddress(
      event.addressId,
      event.userId,
    );

    result.fold(
      (failure) {
        AppLogger.e('Failed to set default address: ${failure.message}');
        emit(AddressError(failure.message));
      },
      (_) {
        emit(const AddressOperationSuccess('Default address updated'));
        add(LoadAddresses(event.userId));
      },
    );
  }
}
