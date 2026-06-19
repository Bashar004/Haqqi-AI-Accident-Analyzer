package com.insurance.ai.liabilityanalyzer.repository;

import com.insurance.ai.liabilityanalyzer.entity.LiabilityAssessmentEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface LiabilityRepository extends JpaRepository<LiabilityAssessmentEntity, Long> {

    // مثال: دالة للبحث عن الحوادث التي كان فيها "الطرف المخطئ" يحتوي على كلمة معينة
    // (مثلاً البحث عن جميع الحوادث التي تسببت فيها "تويوتا")
    // Note: This searches exact match or you can use Containing
    // List<LiabilityAssessmentEntity> findByAtFaultPartyContaining(String partyName);
}