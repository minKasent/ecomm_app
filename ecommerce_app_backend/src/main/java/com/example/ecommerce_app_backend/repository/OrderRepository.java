package com.example.ecommerce_app_backend.repository;

import com.example.ecommerce_app_backend.entity.Order;
import com.example.ecommerce_app_backend.entity.OrderStatus;
import com.example.ecommerce_app_backend.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface OrderRepository extends JpaRepository<Order, Long> {
    List<Order> findByUserOrderByOrderDateDesc(User user);
    
    // Admin queries
    List<Order> findAllByOrderByCreatedAtDesc();
    List<Order> findByStatusOrderByCreatedAtDesc(OrderStatus status);
    List<Order> findTop10ByOrderByCreatedAtDesc();
    long countByStatus(OrderStatus status);
}
