package com.example.ecommerce_app_backend.service;

import com.example.ecommerce_app_backend.dto.AddressDTO;
import com.example.ecommerce_app_backend.dto.AddressRequest;
import com.example.ecommerce_app_backend.entity.Address;
import com.example.ecommerce_app_backend.entity.User;
import com.example.ecommerce_app_backend.repository.AddressRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class AddressService {

    private final AddressRepository addressRepository;

    public List<AddressDTO> getUserAddresses(User user) {
        return addressRepository.findByUserOrderByIsDefaultDesc(user)
                .stream()
                .map(this::toDTO)
                .collect(Collectors.toList());
    }

    @Transactional
    public AddressDTO addAddress(User user, AddressRequest request) {
        Address address = Address.builder()
                .user(user)
                .name(request.getName())
                .phone(request.getPhone())
                .street(request.getStreet())
                .city(request.getCity())
                .state(request.getState())
                .zipCode(request.getZipCode())
                .isDefault(request.isDefault())
                .build();

        Address saved = addressRepository.save(address);

        if (request.isDefault()) {
            addressRepository.clearDefaultExcept(user, saved.getId());
        }

        return toDTO(saved);
    }

    @Transactional
    public AddressDTO updateAddress(User user, Long addressId, AddressRequest request) {
        Address address = addressRepository.findById(addressId)
                .orElseThrow(() -> new RuntimeException("Address not found"));

        if (!address.getUser().getId().equals(user.getId())) {
            throw new RuntimeException("Address does not belong to user");
        }

        address.setName(request.getName());
        address.setPhone(request.getPhone());
        address.setStreet(request.getStreet());
        address.setCity(request.getCity());
        address.setState(request.getState());
        address.setZipCode(request.getZipCode());
        address.setDefault(request.isDefault());

        Address saved = addressRepository.save(address);

        if (request.isDefault()) {
            addressRepository.clearDefaultExcept(user, saved.getId());
        }

        return toDTO(saved);
    }

    @Transactional
    public void deleteAddress(User user, Long addressId) {
        Address address = addressRepository.findById(addressId)
                .orElseThrow(() -> new RuntimeException("Address not found"));

        if (!address.getUser().getId().equals(user.getId())) {
            throw new RuntimeException("Address does not belong to user");
        }

        addressRepository.delete(address);
    }

    @Transactional
    public AddressDTO setDefaultAddress(User user, Long addressId) {
        Address address = addressRepository.findById(addressId)
                .orElseThrow(() -> new RuntimeException("Address not found"));

        if (!address.getUser().getId().equals(user.getId())) {
            throw new RuntimeException("Address does not belong to user");
        }

        addressRepository.clearDefaultExcept(user, addressId);
        address.setDefault(true);
        return toDTO(addressRepository.save(address));
    }

    private AddressDTO toDTO(Address address) {
        return AddressDTO.builder()
                .id(address.getId())
                .name(address.getName())
                .phone(address.getPhone())
                .street(address.getStreet())
                .city(address.getCity())
                .state(address.getState())
                .zipCode(address.getZipCode())
                .isDefault(address.isDefault())
                .build();
    }
}
