package com.insurance.ai.liabilityanalyzer.controller;

import com.insurance.ai.liabilityanalyzer.dto.AIReportResponse;
import com.insurance.ai.liabilityanalyzer.dto.AccidentRequest;
import com.insurance.ai.liabilityanalyzer.service.AccidentService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/accidents")
@RequiredArgsConstructor
public class AccidentController {

    private final AccidentService accidentService;

    @PostMapping
    public ResponseEntity<AIReportResponse> reportAccident(@Valid @ModelAttribute AccidentRequest request) {

        AIReportResponse report = accidentService.analyzeAccident(request);

        return ResponseEntity.ok(report);
    }
}