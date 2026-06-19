package com.insurance.ai.liabilityanalyzer.service;

import com.insurance.ai.liabilityanalyzer.dto.AIReportResponse;
import com.insurance.ai.liabilityanalyzer.dto.AccidentRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
public class AccidentService {

    private final AntiFraudService antiFraudService;
    private final GeminiService geminiService;
    // استبدلنا Repository المباشر بخدمة الحفظ المركزية (Facade Pattern)
    private final AccidentPersistenceService persistenceService;

    @Value("${app.feature.antifraud.enabled}")
    private boolean isAntiFraudEnabled;

    /**
     * الدالة الرئيسية لإدارة عملية تحليل الحادث
     * تقوم بالتنسيق بين: فحص الغش -> الذكاء الاصطناعي -> خدمة الحفظ
     */
    public AIReportResponse analyzeAccident(AccidentRequest request) {
        log.info("🚗 Processing accident request...");

        // 1. تجميع الصور (لإرسالها للـ AI)
        List<MultipartFile> evidence = collectImagesFromRequest(request);

        // 2. فحص الغش (إذا كان مفعلاً في الإعدادات)
        if (isAntiFraudEnabled) {
            log.info("🔍 Running Anti-Fraud checks...");
            // نتحقق من كل صورة على حدة
            evidence.forEach(img -> antiFraudService.validateImageIntegrity(img, request.getUserLatitude(), request.getUserLongitude()));
        } else {
            log.warn("⚠️ Anti-Fraud check is SKIPPED (Disabled in config).");
        }

        // 3. تحليل الذكاء الاصطناعي (Gemini)
        log.info("🤖 Sending images to Gemini AI...");
        AIReportResponse aiResponse = geminiService.analyzeAccidentImages(evidence);

        // 4. الحفظ المركزي (Orchestration Layer) ✅
        // نقوم بتمرير الطلب والنتيجة لخدمة الحفظ لتقوم بتوزيعها على الجداول وتخزين الصور
        persistenceService.saveFullAccidentReport(request, aiResponse);

        return aiResponse;
    }

    // دالة مساعدة لترتيب الكود وتجميع الصور في قائمة واحدة
    private List<MultipartFile> collectImagesFromRequest(AccidentRequest request) {
        List<MultipartFile> list = new ArrayList<>();
        if (request.getSceneImage() != null) list.add(request.getSceneImage());
        if (request.getCarAPlateImage() != null) list.add(request.getCarAPlateImage());
        if (request.getCarADamageImage() != null) list.add(request.getCarADamageImage());
        if (request.getCarBPlateImage() != null) list.add(request.getCarBPlateImage());
        if (request.getCarBDamageImage() != null) list.add(request.getCarBDamageImage());
        return list;
    }
}