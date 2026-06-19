package com.insurance.ai.liabilityanalyzer.dto;

public record VehicleDamage(
        String vehicle_id,
        String damage_description,
        String damage_severity
) {}