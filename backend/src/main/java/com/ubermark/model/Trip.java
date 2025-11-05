package com.ubermark.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;

@Entity
@Table(name = "trips")
public class Trip {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
    
    @NotBlank(message = "Pickup location is required")
    @Column(nullable = false)
    private String pickupLocation;
    
    @NotBlank(message = "Drop-off location is required")
    @Column(nullable = false)
    private String dropoffLocation;
    
    @NotNull(message = "Trip date is required")
    @Column(nullable = false)
    private LocalDate tripDate;
    
    @NotNull(message = "Trip time is required")
    @Column(nullable = false)
    private LocalTime tripTime;
    
    @NotBlank(message = "Vehicle type is required")
    @Column(nullable = false)
    private String vehicleType;
    
    @Min(value = 1, message = "At least 1 passenger is required")
    @Max(value = 8, message = "Maximum 8 passengers allowed")
    @Column(nullable = false)
    private Integer passengerCount;
    
    @Column(nullable = false)
    @Enumerated(EnumType.STRING)
    private TripStatus status = TripStatus.PENDING;
    
    @Column(precision = 10, scale = 2)
    private BigDecimal estimatedFare;
    
    @Column(name = "created_at")
    private java.time.LocalDateTime createdAt;
    
    @Column(name = "updated_at")
    private java.time.LocalDateTime updatedAt;
    
    @PrePersist
    protected void onCreate() {
        createdAt = java.time.LocalDateTime.now();
        updatedAt = java.time.LocalDateTime.now();
    }
    
    @PreUpdate
    protected void onUpdate() {
        updatedAt = java.time.LocalDateTime.now();
    }
    
    // Getters and Setters
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public User getUser() {
        return user;
    }
    
    public void setUser(User user) {
        this.user = user;
    }
    
    public String getPickupLocation() {
        return pickupLocation;
    }
    
    public void setPickupLocation(String pickupLocation) {
        this.pickupLocation = pickupLocation;
    }
    
    public String getDropoffLocation() {
        return dropoffLocation;
    }
    
    public void setDropoffLocation(String dropoffLocation) {
        this.dropoffLocation = dropoffLocation;
    }
    
    public LocalDate getTripDate() {
        return tripDate;
    }
    
    public void setTripDate(LocalDate tripDate) {
        this.tripDate = tripDate;
    }
    
    public LocalTime getTripTime() {
        return tripTime;
    }
    
    public void setTripTime(LocalTime tripTime) {
        this.tripTime = tripTime;
    }
    
    public String getVehicleType() {
        return vehicleType;
    }
    
    public void setVehicleType(String vehicleType) {
        this.vehicleType = vehicleType;
    }
    
    public Integer getPassengerCount() {
        return passengerCount;
    }
    
    public void setPassengerCount(Integer passengerCount) {
        this.passengerCount = passengerCount;
    }
    
    public TripStatus getStatus() {
        return status;
    }
    
    public void setStatus(TripStatus status) {
        this.status = status;
    }
    
    public BigDecimal getEstimatedFare() {
        return estimatedFare;
    }
    
    public void setEstimatedFare(BigDecimal estimatedFare) {
        this.estimatedFare = estimatedFare;
    }
    
    public java.time.LocalDateTime getCreatedAt() {
        return createdAt;
    }
    
    public void setCreatedAt(java.time.LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }
    
    public java.time.LocalDateTime getUpdatedAt() {
        return updatedAt;
    }
    
    public void setUpdatedAt(java.time.LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }
}

