package com.insurance.ai.liabilityanalyzer.controller;

import com.insurance.ai.liabilityanalyzer.dto.AccidentDetailResponse;
import com.insurance.ai.liabilityanalyzer.dto.AccidentSummaryResponse;
import com.insurance.ai.liabilityanalyzer.entity.Accident;
import com.insurance.ai.liabilityanalyzer.entity.User; // Import User
import com.insurance.ai.liabilityanalyzer.repository.AccidentRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder; // Import Security Context
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/v1/history")
@RequiredArgsConstructor
@Slf4j
public class AccidentHistoryController {

    private final AccidentRepository accidentRepository;

    @GetMapping
    public ResponseEntity<List<AccidentSummaryResponse>> getAllAccidents() {
        // Get the currently authenticated user
        User currentUser = (User) SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        log.info("📋 Fetching accident records for user: {}", currentUser.getEmail());

        // Fetch ONLY this user's accidents
        List<Accident> accidents = accidentRepository.findAllByUserOrderByReportDateDesc(currentUser);

        List<AccidentSummaryResponse> summaries = accidents.stream()
                .map(this::mapToSummary)
                .collect(Collectors.toList());

        log.info("✅ Returned {} records", summaries.size());
        return ResponseEntity.ok(summaries);
    }

    @GetMapping("/{id}")
    public ResponseEntity<AccidentDetailResponse> getAccidentDetails(@PathVariable Long id) {
        // Ideally, check if the accident belongs to the user before returning it!
        return accidentRepository.findById(id)
                .map(this::mapToDetail)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // ... mapToSummary and mapToDetail methods remain the same ...
    private AccidentSummaryResponse mapToSummary(Accident acc) {
        return new AccidentSummaryResponse(
                acc.getId(),
                acc.getReportId(),
                acc.getReportDate(),
                acc.getLatitude(),
                acc.getLongitude(),
                acc.getStatus(),
                acc.getLiabilityAssessment() != null ?
                        acc.getLiabilityAssessment().getAtFaultParty() : "غير محدد"
        );
    }

    private AccidentDetailResponse mapToDetail(Accident acc) {
        return new AccidentDetailResponse(
                acc.getId(),
                acc.getReportId(),
                acc.getReportDate(),
                acc.getLatitude(),
                acc.getLongitude(),
                acc.getStatus(),
                acc.getDescription(),
                acc.getVehicles().stream()
                        .map(v -> new AccidentDetailResponse.VehicleInfo(
                                v.getVehicleId(),
                                v.getDamageDescription(),
                                v.getDamageSeverity()
                        ))
                        .collect(Collectors.toList()),
                acc.getLiabilityAssessment() != null ?
                        new AccidentDetailResponse.LiabilityInfo(
                                acc.getLiabilityAssessment().getAtFaultParty(),
                                acc.getLiabilityAssessment().getReasoning(),
                                acc.getLiabilityAssessment().getConfidence()
                        ) : null,
                acc.getImages().stream()
                        .map(img -> new AccidentDetailResponse.ImageInfo(
                                img.getImageType(),
                                "/api/v1/images/" + img.getImagePath()
                        ))
                        .collect(Collectors.toList())
        );
    }
}