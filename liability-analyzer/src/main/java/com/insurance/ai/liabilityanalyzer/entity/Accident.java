package com.insurance.ai.liabilityanalyzer.entity;

import jakarta.persistence.*;
import lombok.Data;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "accidents")
@Data
public class Accident {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true, nullable = false, length = 50)
    private String reportId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    private String status; // PENDING, ANALYZED, CLOSED

    @Column(nullable = false)
    private LocalDateTime reportDate;

    // --- الموقع ---
    @Column(nullable = false)
    private Double latitude;

    @Column(nullable = false)
    private Double longitude;

    @Column(columnDefinition = "TEXT")
    private String description;

    // --- بيانات المبلّغ (اختياري) ---
    private String reporterName;
    private String reporterPhone;
    private String reporterEmail;

    // --- العلاقات ---
    @OneToOne(cascade = CascadeType.ALL)
    @JoinColumn(name = "liability_id", referencedColumnName = "id")
    private LiabilityAssessmentEntity liabilityAssessment;

    @OneToMany(mappedBy = "accident", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Vehicle> vehicles = new ArrayList<>();

    @OneToMany(mappedBy = "accident", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<AccidentImage> images = new ArrayList<>();

    // --- Helper Methods ---
    public void addVehicle(Vehicle vehicle) {
        vehicles.add(vehicle);
        vehicle.setAccident(this);
    }

    public void addImage(AccidentImage image) {
        images.add(image);
        image.setAccident(this);
    }
}