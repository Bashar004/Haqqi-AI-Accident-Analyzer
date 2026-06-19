package com.insurance.ai.liabilityanalyzer.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;
import org.springframework.web.multipart.MultipartFile;

@Data
public class AccidentRequest {

    // --- بيانات الموقع (لمنع الغش) ---
    @NotNull(message = "GPS Latitude is required")
    private Double userLatitude;

    @NotNull(message = "GPS Longitude is required")
    private Double userLongitude;

    // --- بيانات المبلّغ (اختيارية) ---
    private String reporterName;
    private String reporterPhone;
    private String reporterEmail;

    // --- الصور الإجبارية (نظام الـ Wizard) ---

    @NotNull(message = "Scene image is required")
    private MultipartFile sceneImage;

    @NotNull(message = "Car A plate image is required")
    private MultipartFile carAPlateImage;

    @NotNull(message = "Car A damage image is required")
    private MultipartFile carADamageImage;

    @NotNull(message = "Car B plate image is required")
    private MultipartFile carBPlateImage;

    @NotNull(message = "Car B damage image is required")
    private MultipartFile carBDamageImage;
}