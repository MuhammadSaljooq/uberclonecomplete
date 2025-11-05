package com.ubermark.controller;

import com.ubermark.model.Trip;
import com.ubermark.model.TripStatus;
import com.ubermark.dto.TripRequest;
import com.ubermark.service.TripService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/trips")
@CrossOrigin(origins = "http://localhost:3000")
public class TripController {
    
    @Autowired
    private TripService tripService;
    
    private String getCurrentUserEmail() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        return authentication != null ? authentication.getName() : null;
    }
    
    @GetMapping
    public ResponseEntity<List<Trip>> getAllTrips() {
        String email = getCurrentUserEmail();
        List<Trip> trips = tripService.getAllTripsByUser(email);
        return ResponseEntity.ok(trips);
    }
    
    @GetMapping("/{id}")
    public ResponseEntity<Trip> getTripById(@PathVariable Long id) {
        try {
            String email = getCurrentUserEmail();
            Trip trip = tripService.getTripById(id, email);
            return ResponseEntity.ok(trip);
        } catch (RuntimeException e) {
            return ResponseEntity.notFound().build();
        }
    }
    
    @PostMapping
    public ResponseEntity<?> createTrip(@Valid @RequestBody TripRequest tripRequest) {
        try {
            String email = getCurrentUserEmail();
            Trip trip = tripService.createTrip(tripRequest, email);
            return ResponseEntity.status(HttpStatus.CREATED).body(trip);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(new ErrorResponse("Failed to create trip: " + e.getMessage()));
        }
    }
    
    @PutMapping("/{id}/status")
    public ResponseEntity<?> updateTripStatus(
            @PathVariable Long id,
            @RequestParam TripStatus status) {
        try {
            String email = getCurrentUserEmail();
            Trip trip = tripService.updateTripStatus(id, status, email);
            return ResponseEntity.ok(trip);
        } catch (RuntimeException e) {
            return ResponseEntity.notFound().build();
        }
    }
    
    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteTrip(@PathVariable Long id) {
        try {
            String email = getCurrentUserEmail();
            tripService.deleteTrip(id, email);
            return ResponseEntity.noContent().build();
        } catch (RuntimeException e) {
            return ResponseEntity.notFound().build();
        }
    }
    
    // Error response class
    public static class ErrorResponse {
        private String message;
        
        public ErrorResponse(String message) {
            this.message = message;
        }
        
        public String getMessage() {
            return message;
        }
        
        public void setMessage(String message) {
            this.message = message;
        }
    }
}

