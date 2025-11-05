package com.ubermark.service;

import com.ubermark.model.Trip;
import com.ubermark.model.TripStatus;
import com.ubermark.model.User;
import com.ubermark.dto.TripRequest;
import com.ubermark.repository.TripRepository;
import com.ubermark.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;

@Service
@Transactional
public class TripService {
    
    @Autowired
    private TripRepository tripRepository;
    
    @Autowired
    private UserRepository userRepository;
    
    private static final BigDecimal BASE_FARE = new BigDecimal("5.00");
    private static final BigDecimal STANDARD_RATE = new BigDecimal("1.50");
    private static final BigDecimal PREMIUM_RATE = new BigDecimal("2.50");
    private static final BigDecimal XL_RATE = new BigDecimal("2.00");
    
    public List<Trip> getAllTripsByUser(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));
        return tripRepository.findByUserOrderByCreatedAtDesc(user);
    }
    
    public Trip getTripById(Long id, String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));
        return tripRepository.findByIdAndUser(id, user)
                .orElseThrow(() -> new RuntimeException("Trip not found with id: " + id));
    }
    
    public Trip createTrip(TripRequest tripRequest, String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));
        
        Trip trip = new Trip();
        trip.setUser(user);
        trip.setPickupLocation(tripRequest.getPickupLocation());
        trip.setDropoffLocation(tripRequest.getDropoffLocation());
        trip.setTripDate(tripRequest.getTripDate());
        trip.setTripTime(tripRequest.getTripTime());
        trip.setVehicleType(tripRequest.getVehicleType());
        trip.setPassengerCount(tripRequest.getPassengerCount());
        trip.setStatus(TripStatus.PENDING);
        
        // Calculate estimated fare (simplified calculation)
        BigDecimal estimatedFare = calculateFare(tripRequest.getVehicleType());
        trip.setEstimatedFare(estimatedFare);
        
        return tripRepository.save(trip);
    }
    
    public Trip updateTripStatus(Long id, TripStatus status, String email) {
        Trip trip = getTripById(id, email);
        trip.setStatus(status);
        return tripRepository.save(trip);
    }
    
    public void deleteTrip(Long id, String email) {
        Trip trip = getTripById(id, email);
        tripRepository.delete(trip);
    }
    
    private BigDecimal calculateFare(String vehicleType) {
        BigDecimal rate;
        switch (vehicleType.toLowerCase()) {
            case "premium":
                rate = PREMIUM_RATE;
                break;
            case "xl":
                rate = XL_RATE;
                break;
            default:
                rate = STANDARD_RATE;
        }
        
        // Simple fare calculation: base fare + (rate * estimated distance)
        // For demo purposes, we'll use a fixed estimated distance
        BigDecimal estimatedDistance = new BigDecimal("10.0"); // miles
        return BASE_FARE.add(rate.multiply(estimatedDistance));
    }
}

