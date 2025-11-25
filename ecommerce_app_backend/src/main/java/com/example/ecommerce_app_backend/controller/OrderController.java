package com.example.ecommerce_app_backend.controller;

import com.example.ecommerce_app_backend.dto.OrderDTO;
import com.example.ecommerce_app_backend.dto.PlaceOrderRequest;
import com.example.ecommerce_app_backend.service.OrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    @PostMapping
    public ResponseEntity<OrderDTO> placeOrder(@RequestBody(required = false) PlaceOrderRequest request) {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        String email = authentication.getName();
        String deliveryAddress = request != null ? request.getDeliveryAddress() : null;
        String phoneNumber = request != null ? request.getPhoneNumber() : null;
        String notes = request != null ? request.getNotes() : null;
        return ResponseEntity.ok(orderService.placeOrder(email, deliveryAddress, phoneNumber, notes));
    }

    @GetMapping
    public ResponseEntity<List<OrderDTO>> getUserOrders() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        String email = authentication.getName();
        return ResponseEntity.ok(orderService.getUserOrders(email));
    }

    @GetMapping("/{id}")
    public ResponseEntity<OrderDTO> getOrderById(@PathVariable Long id) {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        String email = authentication.getName();
        return ResponseEntity.ok(orderService.getOrderById(email, id));
    }

    @PostMapping("/{id}/cancel")
    public ResponseEntity<OrderDTO> cancelOrder(@PathVariable Long id) {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        String email = authentication.getName();
        return ResponseEntity.ok(orderService.cancelOrder(email, id));
    }
}
