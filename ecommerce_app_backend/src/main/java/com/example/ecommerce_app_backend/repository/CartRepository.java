package com.example.ecommerce_app_backend.repository;

import com.example.ecommerce_app_backend.entity.Cart;
import com.example.ecommerce_app_backend.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface CartRepository extends JpaRepository<Cart, Long> {
    Optional<Cart> findByUser(User user);
}
