package com.insurance.ai.liabilityanalyzer.service;

import com.insurance.ai.liabilityanalyzer.dto.AIReportResponse;
import com.insurance.ai.liabilityanalyzer.dto.AccidentRequest;
import com.insurance.ai.liabilityanalyzer.dto.VehicleDamage;
import com.insurance.ai.liabilityanalyzer.entity.*;
import com.insurance.ai.liabilityanalyzer.repository.AccidentRepository;
import com.insurance.ai.liabilityanalyzer.repository.AuditLogRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
public class AccidentPersistenceService {

    private final AccidentRepository accidentRepository;
    private final AuditLogRepository auditLogRepository;
    private final ImageStorageService imageStorageService;

    /**
     * الدالة الرئيسية لحفظ الحادث كاملاً مع صوره وتقييماته
     */
    @Transactional // مهم جداً: يضمن حفظ كل الجداول أو التراجع في حال الخطأ
    public Accident saveFullAccidentReport(AccidentRequest request, AIReportResponse aiResponse) {

        log.info("💾 Persisting accident data for location [{}, {}]", request.getUserLatitude(), request.getUserLongitude());


        // 1. إنشاء الحادث الرئيسي (Accident Header)
        Accident accident = new Accident();

        try {
            User currentUser = (User) SecurityContextHolder.getContext().getAuthentication().getPrincipal();
            accident.setUser(currentUser);
            log.info("👤 Linking accident to user: {}", currentUser.getEmail());
        } catch (Exception e) {
            log.warn("⚠️ No authenticated user found. Saving accident anonymously (or handle error).");
            // Depending on your logic, you might want to throw an exception here if login is mandatory
        }

        accident.setReportId(generateReportId()); // توليد رقم مرجعي مثل: ACC-2025-1234
        accident.setReportDate(LocalDateTime.now());
        accident.setLatitude(request.getUserLatitude());
        accident.setLongitude(request.getUserLongitude());
        accident.setStatus("ANALYZED");
        accident.setDescription(aiResponse.accident_description());

        accident.setReporterName(request.getReporterName());
        accident.setReporterPhone(request.getReporterPhone());
        accident.setReporterEmail(request.getReporterEmail());

        // 2. تعيين تقييم المسؤولية (Liability Assessment)
        if (aiResponse.liability_assessment() != null) {
            LiabilityAssessmentEntity liability = new LiabilityAssessmentEntity();
            liability.setAtFaultParty(aiResponse.liability_assessment().at_fault_party());
            liability.setReasoning(aiResponse.liability_assessment().reasoning());
            liability.setConfidence(aiResponse.liability_assessment().confidence());

            // الربط (One-to-One)
            accident.setLiabilityAssessment(liability);
        }

        // 3. تعيين المركبات (Vehicles)
        if (aiResponse.vehicles() != null) {
            for (VehicleDamage vDto : aiResponse.vehicles()) {
                Vehicle vehicle = new Vehicle();
                vehicle.setVehicleId(vDto.vehicle_id());
                vehicle.setDamageDescription(vDto.damage_description());
                vehicle.setDamageSeverity(vDto.damage_severity());

                // إضافة للدالة المساعدة في Entity لضبط العلاقة
                accident.addVehicle(vehicle);
            }
        }

        // 4. حفظ الصور فعلياً على القرص + حفظ مساراتها في الداتابيز
        saveImageIfPresent(accident, request.getSceneImage(), "SCENE");
        saveImageIfPresent(accident, request.getCarAPlateImage(), "PLATE_A");
        saveImageIfPresent(accident, request.getCarADamageImage(), "DAMAGE_A");
        saveImageIfPresent(accident, request.getCarBPlateImage(), "PLATE_B");
        saveImageIfPresent(accident, request.getCarBDamageImage(), "DAMAGE_B");

        // 5. الحفظ النهائي في قاعدة البيانات (Cascade سيحفظ الأبناء)
        Accident savedAccident = accidentRepository.save(accident);

        // 6. تسجيل الحدث في Audit Log
        createAuditLog(savedAccident, "CREATED_AND_ANALYZED", "New accident report created via AI Analysis");

        log.info("✅ Accident persisted successfully with ID: {}", savedAccident.getId());
        return savedAccident;
    }

    // --- دوال مساعدة (Helper Methods) ---

    private void saveImageIfPresent(Accident accident, MultipartFile file, String type) {
        if (file != null && !file.isEmpty()) {
            try {
                // حفظ الملف على السيرفر والحصول على اسمه الجديد
                String storedFileName = imageStorageService.store(file);

                // إنشاء كيان الصورة
                AccidentImage imageEntity = new AccidentImage();
                imageEntity.setImagePath(storedFileName);
                imageEntity.setImageType(type);

                accident.addImage(imageEntity);

            } catch (Exception e) {
                log.error("⚠️ Failed to store image type [{}]: {}", type, e.getMessage());
                // لا نوقف العملية، نكمل بدون هذه الصورة
            }
        }
    }

    private void createAuditLog(Accident accident, String type, String desc) {
        AuditLog logEntry = new AuditLog();
        logEntry.setAccident(accident);
        logEntry.setEventType(type);
        logEntry.setEventDescription(desc);
        logEntry.setPerformedBy("SYSTEM_AI");
        logEntry.setPerformedAt(LocalDateTime.now());
        auditLogRepository.save(logEntry);
    }

    private String generateReportId() {
        return "ACC-" + System.currentTimeMillis() % 100000 + "-" + UUID.randomUUID().toString().substring(0, 4).toUpperCase();
    }
}