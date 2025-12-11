package com.example.ecommerce_app_backend.config;

import com.example.ecommerce_app_backend.entity.Category;
import com.example.ecommerce_app_backend.entity.Product;
import com.example.ecommerce_app_backend.entity.Role;
import com.example.ecommerce_app_backend.entity.User;
import com.example.ecommerce_app_backend.repository.CategoryRepository;
import com.example.ecommerce_app_backend.repository.ProductRepository;
import com.example.ecommerce_app_backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.List;

@Component
@RequiredArgsConstructor

public class DataInitializer implements CommandLineRunner {

    private final CategoryRepository categoryRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) throws Exception {
        // Tạo admin account nếu chưa có
        initializeAdmin();
        
        if (categoryRepository.count() == 0) {
            initializeData();
        }
    }

    private void initializeAdmin() {
        // Tạo tài khoản ADMIN mặc định nếu chưa tồn tại
        String adminEmail = "admin@gmail.com";
        
        if (userRepository.findByEmail(adminEmail).isEmpty()) {
            User admin = User.builder()
                    .firstname("Admin")
                    .lastname("System")
                    .email(adminEmail)
                    .password(passwordEncoder.encode("123456"))
                    .role(Role.ADMIN)
                    .build();
            userRepository.save(admin);
            System.out.println("✅ Admin account created: " + adminEmail + " / 123456");
        }
    }

    private void initializeData() {
        // Create Categories with proper food icons from flaticon CDN
        Category fruits = Category.builder()
                .name("Fruits & Vegetables")
                .description("Fresh fruits and vegetables")
                .imageUrl("https://cdn-icons-png.flaticon.com/512/2153/2153786.png")
                .build();

        Category dairy = Category.builder()
                .name("Dairy & Eggs")
                .description("Milk, cheese, yogurt, and eggs")
                .imageUrl("https://cdn-icons-png.flaticon.com/512/3050/3050158.png")
                .build();

        Category meat = Category.builder()
                .name("Meat & Fish")
                .description("Fresh meat, poultry, and seafood")
                .imageUrl("https://cdn-icons-png.flaticon.com/512/1046/1046769.png")
                .build();

        Category bakery = Category.builder()
                .name("Bakery")
                .description("Bread, pastries, and baked goods")
                .imageUrl("https://cdn-icons-png.flaticon.com/512/3348/3348089.png")
                .build();

        Category beverages = Category.builder()
                .name("Beverages")
                .description("Drinks, juices, and refreshments")
                .imageUrl("https://cdn-icons-png.flaticon.com/512/2405/2405479.png")
                .build();

        Category snacks = Category.builder()
                .name("Snacks")
                .description("Chips, cookies, and snacks")
                .imageUrl("https://cdn-icons-png.flaticon.com/512/2553/2553691.png")
                .build();

        List<Category> categories = categoryRepository.saveAll(
                Arrays.asList(fruits, dairy, meat, bakery, beverages, snacks)
        );

        // Create Products for each category with proper food images
        // Fruits & Vegetables
        createProduct("Fresh Apples", "Crispy and sweet red apples from local farms", 
                new BigDecimal("3.99"), "https://cdn-icons-png.flaticon.com/512/415/415733.png", 100, fruits);
        createProduct("Organic Bananas", "Ripe organic bananas, perfect for smoothies", 
                new BigDecimal("2.49"), "https://cdn-icons-png.flaticon.com/512/2909/2909761.png", 150, fruits);
        createProduct("Fresh Carrots", "Farm fresh carrots, perfect for salads", 
                new BigDecimal("1.99"), "https://cdn-icons-png.flaticon.com/512/2153/2153788.png", 80, fruits);
        createProduct("Avocados", "Ripe and ready to eat avocados", 
                new BigDecimal("4.99"), "https://cdn-icons-png.flaticon.com/512/1791/1791339.png", 60, fruits);
        createProduct("Fresh Tomatoes", "Vine-ripened tomatoes, great for cooking", 
                new BigDecimal("2.99"), "https://cdn-icons-png.flaticon.com/512/1202/1202125.png", 90, fruits);

        // Dairy & Eggs
        createProduct("Whole Milk", "Fresh whole milk, 1 gallon", 
                new BigDecimal("4.29"), "https://cdn-icons-png.flaticon.com/512/3050/3050158.png", 50, dairy);
        createProduct("Large Eggs", "Farm fresh eggs, dozen", 
                new BigDecimal("5.99"), "https://cdn-icons-png.flaticon.com/512/1864/1864514.png", 40, dairy);
        createProduct("Greek Yogurt", "Creamy Greek yogurt, plain", 
                new BigDecimal("6.49"), "https://cdn-icons-png.flaticon.com/512/3050/3050128.png", 35, dairy);
        createProduct("Cheddar Cheese", "Aged cheddar cheese block", 
                new BigDecimal("7.99"), "https://cdn-icons-png.flaticon.com/512/517/517561.png", 30, dairy);

        // Meat & Fish
        createProduct("Chicken Breast", "Boneless skinless chicken breast", 
                new BigDecimal("8.99"), "https://cdn-icons-png.flaticon.com/512/1046/1046751.png", 25, meat);
        createProduct("Ground Beef", "Fresh ground beef, 80% lean", 
                new BigDecimal("9.99"), "https://cdn-icons-png.flaticon.com/512/1046/1046769.png", 20, meat);
        createProduct("Atlantic Salmon", "Fresh Atlantic salmon fillet", 
                new BigDecimal("14.99"), "https://cdn-icons-png.flaticon.com/512/2190/2190552.png", 15, meat);

        // Bakery
        createProduct("Whole Wheat Bread", "Freshly baked whole wheat bread", 
                new BigDecimal("3.49"), "https://cdn-icons-png.flaticon.com/512/3348/3348089.png", 40, bakery);
        createProduct("Croissants", "Buttery French croissants, pack of 4", 
                new BigDecimal("5.99"), "https://cdn-icons-png.flaticon.com/512/541/541732.png", 30, bakery);
        createProduct("Bagels", "Fresh bagels, variety pack of 6", 
                new BigDecimal("4.99"), "https://cdn-icons-png.flaticon.com/512/992/992736.png", 35, bakery);

        // Beverages
        createProduct("Orange Juice", "100% pure squeezed orange juice", 
                new BigDecimal("5.49"), "https://cdn-icons-png.flaticon.com/512/2405/2405479.png", 45, beverages);
        createProduct("Sparkling Water", "Natural sparkling mineral water, 6-pack", 
                new BigDecimal("6.99"), "https://cdn-icons-png.flaticon.com/512/824/824239.png", 60, beverages);
        createProduct("Green Tea", "Organic green tea bags, 20 count", 
                new BigDecimal("4.99"), "https://cdn-icons-png.flaticon.com/512/2935/2935413.png", 50, beverages);

        // Snacks
        createProduct("Potato Chips", "Classic salted potato chips", 
                new BigDecimal("3.99"), "https://cdn-icons-png.flaticon.com/512/2553/2553691.png", 70, snacks);
        createProduct("Mixed Nuts", "Premium mixed nuts, roasted and salted", 
                new BigDecimal("8.99"), "https://cdn-icons-png.flaticon.com/512/2224/2224155.png", 40, snacks);
        createProduct("Dark Chocolate", "Premium dark chocolate bar, 70% cocoa", 
                new BigDecimal("4.49"), "https://cdn-icons-png.flaticon.com/512/3020/3020694.png", 55, snacks);
    }

    private void createProduct(String name, String description, BigDecimal price, 
                               String imageUrl, int stock, Category category) {
        Product product = Product.builder()
                .name(name)
                .description(description)
                .price(price)
                .imageUrl(imageUrl)
                .stockQuantity(stock)
                .category(category)
                .build();
        productRepository.save(product);
    }
}
