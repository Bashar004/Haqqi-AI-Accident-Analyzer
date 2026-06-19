package com.insurance.ai.liabilityanalyzer.repository;

import com.insurance.ai.liabilityanalyzer.entity.Vehicle;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface VehicleRepository extends JpaRepository<Vehicle, Long> {

    // مثال: دالة لجلب جميع المركبات المرتبطة بحادث معين (إذا احتجتها منفصلة)
    List<Vehicle> findByAccidentId(Long accidentId);

    // مثال: البحث عن المركبات ذات الضرر "بليغ"
    List<Vehicle> findByDamageSeverity(String damageSeverity);
}