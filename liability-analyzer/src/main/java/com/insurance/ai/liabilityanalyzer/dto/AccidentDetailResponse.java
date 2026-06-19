package com.insurance.ai.liabilityanalyzer.dto;

import java.time.LocalDateTime;
import java.util.List;

/**
 * تفاصيل كاملة للحادث (لشاشة التفاصيل)
 */
public record AccidentDetailResponse(
        Long id,
        String reportId,
        LocalDateTime reportDate,
        Double latitude,
        Double longitude,
        String status,
        String description,
        List<VehicleInfo> vehicles,
        LiabilityInfo liabilityAssessment,
        List<ImageInfo> images
) {
    public record VehicleInfo(
            String vehicleId,
            String damageDescription,
            String damageSeverity
    ) {}

    public record LiabilityInfo(
            String atFaultParty,
            String reasoning,
            String confidence
    ) {}

    public record ImageInfo(
            String imageType,
            String imageUrl
    ) {}
}