package com.example.ecommerce_app_backend.dto;

import com.example.ecommerce_app_backend.entity.OrderStatus;
import lombok.Data;
import lombok.Builder;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OrderDTO {
    private Long id;
    private UserDTO user;
    private LocalDateTime orderDate;
    private LocalDateTime createdAt;
    private String status;
    private BigDecimal totalAmount;
    private BigDecimal deliveryFee;
    private String deliveryAddress;
    private String phoneNumber;
    private String notes;
    private List<OrderItemDTO> items;
}
