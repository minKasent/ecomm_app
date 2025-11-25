package com.example.ecommerce_app_backend.dto;

import lombok.Data;

@Data
public class CategoryDTO {
    private Long id;
    private String name;
    private String description;
    private String imageUrl;
}
