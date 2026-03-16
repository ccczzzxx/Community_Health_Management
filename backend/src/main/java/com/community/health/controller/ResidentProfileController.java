package com.community.health.controller;

import com.community.health.audit.AuditLog;
import com.community.health.common.ApiResponse;
import com.community.health.model.ResidentProfile;
import com.community.health.repository.ResidentProfileRepository;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/residents")
public class ResidentProfileController {

    private final ResidentProfileRepository residentProfileRepository;

    public ResidentProfileController(ResidentProfileRepository residentProfileRepository) {
        this.residentProfileRepository = residentProfileRepository;
    }

    @GetMapping
    public ApiResponse<List<ResidentProfile>> list() {
        return ApiResponse.ok(residentProfileRepository.findAll(Sort.by(Sort.Direction.DESC, "id")));
    }

    @GetMapping("/{id}")
    public ApiResponse<ResidentProfile> detail(@PathVariable Long id) {
        return ApiResponse.ok(residentProfileRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("居民档案不存在")));
    }

    @GetMapping("/me")
    @PreAuthorize("hasRole('RESIDENT')")
    public ApiResponse<ResidentProfile> myProfile() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        String idCard = auth.getName(); // 居民的 username 就是身份证号
        
        // 尝试通过身份证号查找档案
        return residentProfileRepository.findByIdCard(idCard)
            .map(ApiResponse::ok)
            .orElseGet(() -> {
                // 如果没有找到 idCard 匹配的，尝试通过 archiveNo 匹配 (兼容旧数据)
                return residentProfileRepository.findByArchiveNo("ARCH-" + idCard)
                    .map(ApiResponse::ok)
                    .orElseThrow(() -> new EntityNotFoundException("未找到您的健康档案，请联系社区医生建立档案"));
            });
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN')")
    @AuditLog(module = "居民档案", action = "创建")
    public ApiResponse<ResidentProfile> create(@RequestBody ResidentProfile residentProfile) {
        if (residentProfile.getArchiveNo() == null || residentProfile.getArchiveNo().isBlank()) {
            residentProfile.setArchiveNo("ARC" + System.currentTimeMillis());
        }
        if (residentProfile.getArchiveDate() == null) {
            residentProfile.setArchiveDate(LocalDate.now());
        }
        return ApiResponse.ok("创建成功", residentProfileRepository.save(residentProfile));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN')")
    @AuditLog(module = "居民档案", action = "更新")
    public ApiResponse<ResidentProfile> update(@PathVariable Long id, @RequestBody ResidentProfile request) {
        ResidentProfile db = residentProfileRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("居民档案不存在"));
        db.setArchiveNo(request.getArchiveNo());
        db.setName(request.getName());
        db.setGender(request.getGender());
        db.setBirthDate(request.getBirthDate());
        db.setIdCard(request.getIdCard());
        db.setPhone(request.getPhone());
        db.setAddress(request.getAddress());
        db.setOccupation(request.getOccupation());
        db.setArchiveDate(request.getArchiveDate());
        db.setArchiveOrg(request.getArchiveOrg());
        return ApiResponse.ok("更新成功", residentProfileRepository.save(db));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN')")
    @AuditLog(module = "居民档案", action = "删除")
    public ApiResponse<String> delete(@PathVariable Long id) {
        residentProfileRepository.deleteById(id);
        return ApiResponse.ok("删除成功", "ok");
    }
}
