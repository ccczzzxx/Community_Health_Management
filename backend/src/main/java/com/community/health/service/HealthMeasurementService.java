package com.community.health.service;

import com.community.health.model.HealthMeasurement;
import com.community.health.repository.HealthMeasurementRepository;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Service
public class HealthMeasurementService {

    private final HealthMeasurementRepository healthMeasurementRepository;
    private final AlertService alertService;

    public HealthMeasurementService(HealthMeasurementRepository healthMeasurementRepository, AlertService alertService) {
        this.healthMeasurementRepository = healthMeasurementRepository;
        this.alertService = alertService;
    }

    public HealthMeasurement saveMeasurement(HealthMeasurement measurement) {
        if (measurement.getMeasuredAt() == null) {
            measurement.setMeasuredAt(LocalDateTime.now());
        }
        if (measurement.getSourceType() == null || measurement.getSourceType().isBlank()) {
            measurement.setSourceType("MANUAL");
        }

        List<String> abnormalReasons = findAbnormalReasons(measurement);
        measurement.setAlertFlag(!abnormalReasons.isEmpty());
        HealthMeasurement saved = healthMeasurementRepository.save(measurement);

        if (!abnormalReasons.isEmpty()) {
            String message = "检测指标异常: " + String.join("；", abnormalReasons);
            alertService.createAlert(saved.getResidentId(), "HEALTH_METRIC", "HIGH", message, "MEASUREMENT", saved.getId());
        }
        return saved;
    }

    private List<String> findAbnormalReasons(HealthMeasurement measurement) {
        List<String> reasons = new ArrayList<>();

        if (measurement.getSystolicBp() != null && (measurement.getSystolicBp() > 140 || measurement.getSystolicBp() < 90)) {
            reasons.add("收缩压异常(" + measurement.getSystolicBp() + ")");
        }
        if (measurement.getDiastolicBp() != null && (measurement.getDiastolicBp() > 90 || measurement.getDiastolicBp() < 60)) {
            reasons.add("舒张压异常(" + measurement.getDiastolicBp() + ")");
        }
        if (measurement.getBloodSugar() != null &&
                (measurement.getBloodSugar().compareTo(new BigDecimal("6.1")) > 0
                        || measurement.getBloodSugar().compareTo(new BigDecimal("3.9")) < 0)) {
            reasons.add("血糖异常(" + measurement.getBloodSugar() + ")");
        }
        if (measurement.getBloodLipid() != null && measurement.getBloodLipid().compareTo(new BigDecimal("5.2")) > 0) {
            reasons.add("血脂偏高(" + measurement.getBloodLipid() + ")");
        }
        if (measurement.getHeartRate() != null && (measurement.getHeartRate() > 100 || measurement.getHeartRate() < 60)) {
            reasons.add("心率异常(" + measurement.getHeartRate() + ")");
        }
        return reasons;
    }
}
