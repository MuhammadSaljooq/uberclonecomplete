package com.ubermark.dto;

import jakarta.validation.constraints.*;
import java.time.LocalDate;
import java.time.LocalTime;

public class TripRequest {
    
    @NotBlank(message = "Pickup location is required")
    private String pickupLocation;
    
    @NotBlank(message = "Drop-off location is required")
    private String dropoffLocation;
    
    @NotNull(message = "Trip date is required")
    private LocalDate tripDate;
    
    @NotNull(message = "Trip time is required")
    private LocalTime tripTime;
    
    @NotBlank(message = "Vehicle type is required")
    private String vehicleType;
    
    @Min(value = 1, message = "At least 1 passenger is required")
    @Max(value = 8, message = "Maximum 8 passengers allowed")
    private Integer passengerCount;
    
    // Getters and Setters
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
}

