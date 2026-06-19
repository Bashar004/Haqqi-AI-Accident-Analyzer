package com.insurance.ai.liabilityanalyzer.dto;

import java.util.List;

// الكائن الرئيسي للتقرير
public record AIReportResponse(
        String accident_description,
        List<VehicleDamage> vehicles,
        LiabilityAssessment liability_assessment
) {}