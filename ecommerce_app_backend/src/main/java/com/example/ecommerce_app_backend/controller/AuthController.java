package com.example.ecommerce_app_backend.controller;

import com.example.ecommerce_app_backend.dto.AuthenticationRequest;
import com.example.ecommerce_app_backend.dto.AuthenticationResponse;
import com.example.ecommerce_app_backend.dto.RegisterRequest;
import com.example.ecommerce_app_backend.dto.ResetPasswordRequest;
import com.example.ecommerce_app_backend.service.AuthenticationService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthenticationService service;

    @PostMapping("/register")
    public ResponseEntity<AuthenticationResponse> register(
            @RequestBody RegisterRequest request
    ) {
        return ResponseEntity.ok(service.register(request));
    }

    @PostMapping("/authenticate")
    public ResponseEntity<AuthenticationResponse> authenticate(
            @RequestBody AuthenticationRequest request
    ) {
        return ResponseEntity.ok(service.authenticate(request));
    }

    @PostMapping("/reset-password")
    public ResponseEntity<?> resetPassword(
            @RequestBody ResetPasswordRequest request
    ) {
        service.requestPasswordReset(request);
        return ResponseEntity.ok().body(
                java.util.Map.of("message", "Reset instructions have been sent (placeholder)")
        );
    }
}
