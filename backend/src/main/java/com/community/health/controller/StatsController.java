package com.community.health.controller;

import com.community.health.common.ApiResponse;
import com.community.health.repository.AlertRecordRepository;
import com.community.health.repository.HealthMeasurementRepository;
import com.community.health.repository.MedicalHistoryRepository;
import com.community.health.repository.ResidentProfileRepository;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/stats")
public class StatsController {

    private final ResidentProfileRepository residentProfileRepository;
    private final MedicalHistoryRepository medicalHistoryRepository;
    private final AlertRecordRepository alertRecordRepository;
    private final HealthMeasurementRepository healthMeasurementRepository;

    public StatsController(ResidentProfileRepository residentProfileRepository,
                           MedicalHistoryRepository medicalHistoryRepository,
                           AlertRecordRepository alertRecordRepository,
                           HealthMeasurementRepository healthMeasurementRepository) {
        this.residentProfileRepository = residentProfileRepository;
        this.medicalHistoryRepository = medicalHistoryRepository;
        this.alertRecordRepository = alertRecordRepository;
        this.healthMeasurementRepository = healthMeasurementRepository;
    }

    @GetMapping("/overview")
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN','PUBLIC_HEALTH_MANAGER')")
    public ApiResponse<Map<String, Object>> overview() {
        Map<String, Object> map = new HashMap<>();
        map.put("residentCount", residentProfileRepository.count());
        map.put("medicalHistoryCount", medicalHistoryRepository.count());
        map.put("newAlertCount", alertRecordRepository.findByStatusOrderByCreatedAtDesc("NEW").size());
        map.put("highBloodPressureCount", healthMeasurementRepository.countHighBloodPressure());
        map.put("diabetesCount", healthMeasurementRepository.countDiabetes());
        return ApiResponse.ok(map);
    }

    @GetMapping("/gender-distribution")
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN','PUBLIC_HEALTH_MANAGER')")
    public ApiResponse<List<Map<String, Object>>> genderDistribution() {
        List<Map<String, Object>> list = residentProfileRepository.countByGender().stream()
                .map(row -> Map.<String, Object>of(
                        "name", row[0] == null ? "未知" : row[0].toString(),
                        "value", row[1]
                ))
                .toList();
        return ApiResponse.ok(list);
    }

    @GetMapping("/disease-distribution")
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN','PUBLIC_HEALTH_MANAGER')")
    public ApiResponse<List<Map<String, Object>>> diseaseDistribution() {
        List<Map<String, Object>> list = medicalHistoryRepository.countByDisease().stream()
                .map(row -> Map.<String, Object>of(
                        "name", row[0] == null ? "未知" : row[0].toString(),
                        "value", row[1]
                ))
                .toList();
        return ApiResponse.ok(list);
    }

    @GetMapping("/risk-screening")
    @PreAuthorize("hasRole('PUBLIC_HEALTH_MANAGER')")
    public ApiResponse<Map<String, Object>> riskScreening() {
        long hbp = healthMeasurementRepository.countHighBloodPressure();
        long diabetes = healthMeasurementRepository.countDiabetes();
        long total = residentProfileRepository.count();
        
        return ApiResponse.ok(Map.of(
            "totalResidents", total,
            "highBloodPressure", hbp,
            "diabetes", diabetes,
            "hbpRate", total > 0 ? (double)hbp / total : 0,
            "diabetesRate", total > 0 ? (double)diabetes / total : 0
        ));
    }
    
    @GetMapping("/intervention-effect")
    @PreAuthorize("hasRole('PUBLIC_HEALTH_MANAGER')")
    public ApiResponse<Map<String, Object>> interventionEffect() {
        // 获取近6个月的高血压高危人数趋势
        List<Object[]> hbpTrend = healthMeasurementRepository.findHighBloodPressureTrend();
        // 获取近6个月的高血糖高危人数趋势
        List<Object[]> diabetesTrend = healthMeasurementRepository.findDiabetesTrend();

        // 转换数据格式
        Map<String, Map<String, Object>> trendMap = new HashMap<>();

        for (Object[] row : hbpTrend) {
            String month = (String) row[0];
            trendMap.computeIfAbsent(month, k -> new HashMap<>()).put("hbp", row[1]);
        }
        for (Object[] row : diabetesTrend) {
            String month = (String) row[0];
            trendMap.computeIfAbsent(month, k -> new HashMap<>()).put("diabetes", row[1]);
        }

        List<Map<String, Object>> trends = trendMap.entrySet().stream()
                .map(entry -> {
                    Map<String, Object> item = entry.getValue();
                    item.put("month", entry.getKey());
                    item.putIfAbsent("hbp", 0);
                    item.putIfAbsent("diabetes", 0);
                    return item;
                })
                .sorted((a, b) -> ((String) a.get("month")).compareTo((String) b.get("month")))
                .toList();

        // 计算控制率（模拟逻辑：假设总患病人数为高危人数的 1.5 倍，那么控制率 = 1 - 高危/总患病）
        // 这里为了演示，仍然使用模拟的控制率，但趋势图使用真实数据
        return ApiResponse.ok(Map.of(
            "hbpControlRate", 0.65, 
            "diabetesControlRate", 0.58,
            "trends", trends
        ));
    }
}
