package com.community.health.controller;

import com.community.health.audit.AuditLog;
import com.community.health.common.ApiResponse;
import com.community.health.model.HealthMeasurement;
import com.community.health.repository.HealthMeasurementRepository;
import com.community.health.service.HealthMeasurementService;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/measurements")
public class HealthMeasurementController {

    private final HealthMeasurementRepository healthMeasurementRepository;
    private final HealthMeasurementService healthMeasurementService;

    public HealthMeasurementController(HealthMeasurementRepository healthMeasurementRepository,
                                       HealthMeasurementService healthMeasurementService) {
        this.healthMeasurementRepository = healthMeasurementRepository;
        this.healthMeasurementService = healthMeasurementService;
    }

    @GetMapping
    public ApiResponse<List<HealthMeasurement>> list(@RequestParam(required = false) Long residentId) {
        List<HealthMeasurement> list = residentId == null
                ? healthMeasurementRepository.findAll(Sort.by(Sort.Direction.DESC, "measuredAt"))
                : healthMeasurementRepository.findByResidentIdOrderByMeasuredAtDesc(residentId);
        return ApiResponse.ok(list);
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN')")
    @AuditLog(module = "健康检测", action = "录入体征")
    public ApiResponse<HealthMeasurement> create(@RequestBody HealthMeasurement request) {
        return ApiResponse.ok("录入成功", healthMeasurementService.saveMeasurement(request));
    }

    @GetMapping("/trend/{residentId}")
    public ApiResponse<List<HealthMeasurement>> trend(@PathVariable Long residentId) {
        return ApiResponse.ok(healthMeasurementRepository.findTop20ByResidentIdOrderByMeasuredAtAsc(residentId));
    }
}
