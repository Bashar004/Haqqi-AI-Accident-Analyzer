package com.insurance.ai.liabilityanalyzer.repository;

import com.insurance.ai.liabilityanalyzer.entity.AccidentImage;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface ImageRepository extends JpaRepository<AccidentImage, Long> {

    // دالة لجلب جميع الصور التابعة لحادث معين
    List<AccidentImage> findByAccidentId(Long accidentId);
}