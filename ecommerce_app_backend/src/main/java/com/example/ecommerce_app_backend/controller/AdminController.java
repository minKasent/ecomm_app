package com.example.ecommerce_app_backend.controller;

import com.example.ecommerce_app_backend.dto.OrderDTO;
import com.example.ecommerce_app_backend.dto.OrderItemDTO;
import com.example.ecommerce_app_backend.dto.ProductDTO;
import com.example.ecommerce_app_backend.dto.UserDTO;
import com.example.ecommerce_app_backend.entity.Order;
import com.example.ecommerce_app_backend.entity.OrderStatus;
import com.example.ecommerce_app_backend.entity.Product;
import com.example.ecommerce_app_backend.entity.User;
import com.example.ecommerce_app_backend.repository.OrderRepository;
import com.example.ecommerce_app_backend.repository.ProductRepository;
import com.example.ecommerce_app_backend.repository.UserRepository;
import com.example.ecommerce_app_backend.service.NotificationService;
import com.example.ecommerce_app_backend.service.ProductService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * Admin Controller - Chỉ ADMIN mới có quyền truy cập
 * 
 * Quyền của ADMIN:
 * 1. Quản lý sản phẩm (CRUD)
 * 2. Quản lý đơn hàng (xem tất cả, cập nhật trạng thái)
 * 3. Quản lý người dùng (xem danh sách, khóa/mở khóa)
 * 4. Xem thống kê dashboard
 */
@RestController
@RequestMapping("/api/v1/admin")
@RequiredArgsConstructor
@PreAuthorize("hasAuthority('ADMIN')")
public class AdminController {

    private final ProductRepository productRepository;
    private final OrderRepository orderRepository;
    private final UserRepository userRepository;
    private final ProductService productService;
    private final NotificationService notificationService;

    // ==================== DASHBOARD ====================
    
    @GetMapping("/dashboard")
    public ResponseEntity<Map<String, Object>> getDashboard() {
        Map<String, Object> dashboard = new HashMap<>();
        
        // Statistics only - no complex objects to avoid JSON serialization issues
        dashboard.put("totalProducts", productRepository.count());
        dashboard.put("totalOrders", orderRepository.count());
        dashboard.put("totalUsers", userRepository.count());
        dashboard.put("pendingOrders", orderRepository.countByStatus(OrderStatus.PENDING));
        
        return ResponseEntity.ok(dashboard);
    }

    // ==================== QUẢN LÝ SẢN PHẨM ====================
    
    @PostMapping("/products")
    public ResponseEntity<ProductDTO> createProduct(@RequestBody ProductDTO productDTO) {
        return ResponseEntity.ok(productService.createProduct(productDTO));
    }

    @PutMapping("/products/{id}")
    public ResponseEntity<ProductDTO> updateProduct(
            @PathVariable Long id,
            @RequestBody ProductDTO productDTO) {
        return ResponseEntity.ok(productService.updateProduct(id, productDTO));
    }

    @DeleteMapping("/products/{id}")
    public ResponseEntity<Void> deleteProduct(@PathVariable Long id) {
        productService.deleteProduct(id);
        return ResponseEntity.ok().build();
    }

    // ==================== QUẢN LÝ ĐƠN HÀNG ====================
    
    @GetMapping("/orders")
    public ResponseEntity<List<OrderDTO>> getAllOrders() {
        List<Order> orders = orderRepository.findAllByOrderByCreatedAtDesc();
        List<OrderDTO> orderDTOs = orders.stream()
                .map(this::convertToOrderDTO)
                .collect(Collectors.toList());
        return ResponseEntity.ok(orderDTOs);
    }

    @GetMapping("/orders/status/{status}")
    public ResponseEntity<List<OrderDTO>> getOrdersByStatus(@PathVariable OrderStatus status) {
        List<Order> orders = orderRepository.findByStatusOrderByCreatedAtDesc(status);
        List<OrderDTO> orderDTOs = orders.stream()
                .map(this::convertToOrderDTO)
                .collect(Collectors.toList());
        return ResponseEntity.ok(orderDTOs);
    }

    @PutMapping("/orders/{id}/status")
    public ResponseEntity<OrderDTO> updateOrderStatus(
            @PathVariable Long id,
            @RequestParam OrderStatus status) {
        Order order = orderRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Order not found"));
        
        OrderStatus previousStatus = order.getStatus();
        
        // Nếu đơn hàng được chuyển sang trạng thái CANCELLED, hoàn lại số lượng kho
        if (status == OrderStatus.CANCELLED && previousStatus != OrderStatus.CANCELLED) {
            order.getItems().forEach(item -> {
                Product product = item.getProduct();
                product.setStockQuantity(product.getStockQuantity() + item.getQuantity());
                productRepository.save(product);
            });
        }
        
        order.setStatus(status);
        Order savedOrder = orderRepository.save(order);
        
        // Gửi thông báo đến khách hàng
        notificationService.createOrderStatusNotification(savedOrder, status);
        
        return ResponseEntity.ok(convertToOrderDTO(savedOrder));
    }
    
    private OrderDTO convertToOrderDTO(Order order) {
        UserDTO userDTO = null;
        if (order.getUser() != null) {
            userDTO = new UserDTO();
            userDTO.setId(order.getUser().getId());
            userDTO.setEmail(order.getUser().getEmail());
            userDTO.setFirstName(order.getUser().getFirstname());
            userDTO.setLastName(order.getUser().getLastname());
            userDTO.setRole(order.getUser().getRole() != null ? order.getUser().getRole().name() : "USER");
        }
        
        List<OrderItemDTO> itemDTOs = null;
        if (order.getItems() != null) {
            itemDTOs = order.getItems().stream()
                    .map(item -> OrderItemDTO.builder()
                            .id(item.getId())
                            .productId(item.getProduct() != null ? item.getProduct().getId() : null)
                            .productName(item.getProduct() != null ? item.getProduct().getName() : "Unknown")
                            .productImageUrl(item.getProduct() != null ? item.getProduct().getImageUrl() : null)
                            .quantity(item.getQuantity())
                            .price(item.getPrice())
                            .build())
                    .collect(Collectors.toList());
        }
        
        return OrderDTO.builder()
                .id(order.getId())
                .user(userDTO)
                .orderDate(order.getOrderDate())
                .createdAt(order.getCreatedAt())
                .status(order.getStatus() != null ? order.getStatus().name() : "PENDING")
                .totalAmount(order.getTotalAmount())
                .deliveryFee(order.getDeliveryFee())
                .deliveryAddress(order.getDeliveryAddress())
                .phoneNumber(order.getPhoneNumber())
                .notes(order.getNotes())
                .items(itemDTOs)
                .build();
    }

    // ==================== QUẢN LÝ NGƯỜI DÙNG ====================
    
    @GetMapping("/users")
    public ResponseEntity<List<UserDTO>> getAllUsers() {
        List<User> users = userRepository.findAll();
        List<UserDTO> userDTOs = users.stream()
                .map(this::convertToUserDTO)
                .collect(Collectors.toList());
        return ResponseEntity.ok(userDTOs);
    }

    @GetMapping("/users/{id}")
    public ResponseEntity<UserDTO> getUserById(@PathVariable Long id) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("User not found"));
        return ResponseEntity.ok(convertToUserDTO(user));
    }
    
    private UserDTO convertToUserDTO(User user) {
        UserDTO dto = new UserDTO();
        dto.setId(user.getId());
        dto.setEmail(user.getEmail());
        dto.setFirstName(user.getFirstname());
        dto.setLastName(user.getLastname());
        dto.setRole(user.getRole() != null ? user.getRole().name() : "USER");
        return dto;
    }
}
