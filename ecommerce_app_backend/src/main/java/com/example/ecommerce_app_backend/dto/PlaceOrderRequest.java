package com.example.ecommerce_app_backend.dto;

import lombok.Data;

@Data
public class PlaceOrderRequest {
    private String deliveryAddress;
    private String phoneNumber;
    private String notes;
}
