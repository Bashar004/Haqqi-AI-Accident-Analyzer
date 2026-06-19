package com.insurance.ai.liabilityanalyzer.repository;

import com.insurance.ai.liabilityanalyzer.entity.Accident;
import com.insurance.ai.liabilityanalyzer.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AccidentRepository extends JpaRepository<Accident, Long> {
    // دالة لجلب الحوادث مرتبة من الأحدث للأقدم (لشاشة التاريخ)
    List<Accident> findAllByOrderByReportDateDesc();
    List<Accident> findAllByUserOrderByReportDateDesc(User user);

}