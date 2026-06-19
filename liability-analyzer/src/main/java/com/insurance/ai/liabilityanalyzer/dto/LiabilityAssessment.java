package com.insurance.ai.liabilityanalyzer.dto;

public record LiabilityAssessment(
        String at_fault_party,
        String reasoning,
        String confidence
) {}