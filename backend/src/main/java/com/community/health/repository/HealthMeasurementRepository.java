package com.community.health.repository;

import com.community.health.model.HealthMeasurement;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface HealthMeasurementRepository extends JpaRepository<HealthMeasurement, Long> {

    List<HealthMeasurement> findByResidentIdOrderByMeasuredAtDesc(Long residentId);

    List<HealthMeasurement> findTop20ByResidentIdOrderByMeasuredAtAsc(Long residentId);

    // 统计高血压人群（收缩压>=140 或 舒张压>=90）
    @org.springframework.data.jpa.repository.Query("select count(distinct h.residentId) from HealthMeasurement h where h.systolicBp >= 140 or h.diastolicBp >= 90")
    long countHighBloodPressure();

    // 统计高血糖人群（空腹血糖>=7.0）
    @org.springframework.data.jpa.repository.Query("select count(distinct h.residentId) from HealthMeasurement h where h.bloodSugar >= 7.0")
    long countDiabetes();
    
    // 查询高血压高危人群详情
    @org.springframework.data.jpa.repository.Query("select distinct h.residentId from HealthMeasurement h where h.systolicBp >= 140 or h.diastolicBp >= 90")
    List<Long> findHighBloodPressureRiskIds();
    
    // 查询糖尿病高危人群详情
    @org.springframework.data.jpa.repository.Query("select distinct h.residentId from HealthMeasurement h where h.bloodSugar >= 7.0")
    List<Long> findDiabetesRiskIds();
    
    // 按月统计高血压人数
    @org.springframework.data.jpa.repository.Query(value = "SELECT DATE_FORMAT(measured_at, '%Y-%m') as month, COUNT(DISTINCT resident_id) FROM health_measurements WHERE systolic_bp >= 140 OR diastolic_bp >= 90 GROUP BY month ORDER BY month DESC LIMIT 6", nativeQuery = true)
    List<Object[]> findHighBloodPressureTrend();

    // 按月统计高血糖人数
    @org.springframework.data.jpa.repository.Query(value = "SELECT DATE_FORMAT(measured_at, '%Y-%m') as month, COUNT(DISTINCT resident_id) FROM health_measurements WHERE blood_sugar >= 7.0 GROUP BY month ORDER BY month DESC LIMIT 6", nativeQuery = true)
    List<Object[]> findDiabetesTrend();
}
