package com.community.health.controller;

import com.community.health.audit.AuditLog;
import com.community.health.common.ApiResponse;
import com.community.health.model.MedicalHistory;
import com.community.health.repository.MedicalHistoryRepository;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/medical-histories")
public class MedicalHistoryController {

    private final MedicalHistoryRepository medicalHistoryRepository;

    public MedicalHistoryController(MedicalHistoryRepository medicalHistoryRepository) {
        this.medicalHistoryRepository = medicalHistoryRepository;
    }

    @GetMapping
    public ApiResponse<List<MedicalHistory>> list(@RequestParam(required = false) Long residentId) {
        List<MedicalHistory> list = residentId == null
                ? medicalHistoryRepository.findAll(Sort.by(Sort.Direction.DESC, "id"))
                : medicalHistoryRepository.findByResidentIdOrderByCreatedAtDesc(residentId);
        return ApiResponse.ok(list);
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN')")
    @AuditLog(module = "健康信息", action = "创建病史")
    public ApiResponse<MedicalHistory> create(@RequestBody MedicalHistory request) {
        return ApiResponse.ok("创建成功", medicalHistoryRepository.save(request));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN')")
    @AuditLog(module = "健康信息", action = "更新病史")
    public ApiResponse<MedicalHistory> update(@PathVariable Long id, @RequestBody MedicalHistory request) {
        MedicalHistory db = medicalHistoryRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("健康信息不存在"));
        db.setResidentId(request.getResidentId());
        db.setDiseaseName(request.getDiseaseName());
        db.setDiagnosedDate(request.getDiagnosedDate());
        db.setTreatmentStatus(request.getTreatmentStatus());
        db.setFamilyDisease(request.getFamilyDisease());
        db.setFamilyRelation(request.getFamilyRelation());
        db.setAllergen(request.getAllergen());
        db.setAllergicReaction(request.getAllergicReaction());
        db.setSmokingHabit(request.getSmokingHabit());
        db.setDrinkingHabit(request.getDrinkingHabit());
        db.setDietHabit(request.getDietHabit());
        db.setExerciseHabit(request.getExerciseHabit());
        return ApiResponse.ok("更新成功", medicalHistoryRepository.save(db));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN')")
    @AuditLog(module = "健康信息", action = "删除病史")
    public ApiResponse<String> delete(@PathVariable Long id) {
        medicalHistoryRepository.deleteById(id);
        return ApiResponse.ok("删除成功", "ok");
    }
}
