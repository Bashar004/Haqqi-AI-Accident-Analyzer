package com.insurance.ai.liabilityanalyzer.entity;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Table(name = "liability_assessments")
@Data
public class LiabilityAssessmentEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String atFaultParty; // الطرف المخطئ

    @Column(columnDefinition = "TEXT")
    private String reasoning; // السبب القانوني (نص طويل)

    private String confidence; // نسبة الثقة

    // سنربطه لاحقاً بتقرير الحادث

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getAtFaultParty() {
        return atFaultParty;
    }

    public void setAtFaultParty(String atFaultParty) {
        this.atFaultParty = atFaultParty;
    }

    public String getReasoning() {
        return reasoning;
    }

    public void setReasoning(String reasoning) {
        this.reasoning = reasoning;
    }

    public String getConfidence() {
        return confidence;
    }

    public void setConfidence(String confidence) {
        this.confidence = confidence;
    }
}