package com.insurance.ai.liabilityanalyzer.dto;

import java.time.LocalDateTime;

/**
 * ملخص بسيط للحادث (لقائمة التاريخ)
 */
public record AccidentSummaryResponse(
        Long id,
        String reportId,
        LocalDateTime reportDate,
        Double latitude,
        Double longitude,
        String status,
        String atFaultParty
) {}