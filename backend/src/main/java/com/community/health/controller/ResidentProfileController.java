package com.community.health.controller;

import com.community.health.audit.AuditLog;
import com.community.health.common.ApiResponse;
import com.community.health.dto.ResidentProfileCreateRequest;
import com.community.health.model.ResidentProfile;
import com.community.health.model.UserAccount;
import com.community.health.repository.ResidentProfileRepository;
import com.community.health.repository.UserAccountRepository;
import jakarta.persistence.EntityNotFoundException;
import jakarta.validation.Valid;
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
    private final UserAccountRepository userAccountRepository;

    public ResidentProfileController(ResidentProfileRepository residentProfileRepository,
                                     UserAccountRepository userAccountRepository) {
        this.residentProfileRepository = residentProfileRepository;
        this.userAccountRepository = userAccountRepository;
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

    @PostMapping("/me")
    @PreAuthorize("hasRole('RESIDENT')")
    @AuditLog(module = "居民档案", action = "自助创建")
    public ApiResponse<ResidentProfile> createMyProfile(@Valid @RequestBody ResidentProfileCreateRequest request) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        UserAccount user = userAccountRepository.findByUsername(auth.getName())
                .orElseThrow(() -> new EntityNotFoundException("用户不存在"));

        // 1. 检查当前用户是否已经关联了档案
        if (residentProfileRepository.findByUser(user).isPresent()) {
            throw new IllegalArgumentException("您的档案已存在，请勿重复创建");
        }

        // 2. 检查该身份证号是否已经有档案存在 (防止不同账号使用同一身份证)
        if (residentProfileRepository.findByIdCard(user.getUsername()).isPresent()) {
            throw new IllegalArgumentException("该身份证号对应的档案已存在");
        }

        ResidentProfile profile = new ResidentProfile();
        profile.setUser(user);
        profile.setArchiveNo("ARCH-" + user.getUsername());
        
        // 姓名逻辑：如果用户账户中的真实姓名不为空，则直接使用；否则使用输入的姓名
        String name = (user.getFullName() != null && !user.getFullName().isBlank()) 
                      ? user.getFullName() 
                      : request.getName();
        
        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("姓名不能为空");
        }
        
        profile.setName(name);
        profile.setGender(request.getGender());
        profile.setBirthDate(request.getBirthDate());
        profile.setIdCard(user.getUsername()); // 强制使用账号的用户名作为身份证号
        profile.setAddress(request.getAddress());
        profile.setOccupation(request.getOccupation());
        profile.setArchiveDate(request.getArchiveDate() != null ? request.getArchiveDate() : LocalDate.now());
        profile.setArchiveOrg(request.getArchiveOrg());

        return ApiResponse.ok("档案创建成功", residentProfileRepository.save(profile));
    }

    @PutMapping("/me")
    @PreAuthorize("hasRole('RESIDENT')")
    @AuditLog(module = "居民档案", action = "自助更新")
    public ApiResponse<ResidentProfile> updateMyProfile(@Valid @RequestBody ResidentProfileCreateRequest request) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        UserAccount user = userAccountRepository.findByUsername(auth.getName())
                .orElseThrow(() -> new EntityNotFoundException("用户不存在"));

        ResidentProfile profile = residentProfileRepository.findByUser(user)
                .orElseThrow(() -> new EntityNotFoundException("未找到您的健康档案，请先建立档案"));

        // 姓名逻辑：如果用户账户中的真实姓名不为空，则不可通过此接口修改姓名
        if (user.getFullName() == null || user.getFullName().isBlank()) {
            if (request.getName() != null && !request.getName().isBlank()) {
                profile.setName(request.getName());
            }
        }
        
        profile.setGender(request.getGender());
        profile.setBirthDate(request.getBirthDate());
        profile.setAddress(request.getAddress());
        profile.setOccupation(request.getOccupation());
        if (request.getArchiveDate() != null) {
            profile.setArchiveDate(request.getArchiveDate());
        }
        if (request.getArchiveOrg() != null) {
            profile.setArchiveOrg(request.getArchiveOrg());
        }

        return ApiResponse.ok("档案更新成功", residentProfileRepository.save(profile));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN')")
    @AuditLog(module = "居民档案", action = "创建")
    public ApiResponse<ResidentProfile> create(@RequestBody ResidentProfile residentProfile) {
        // 1. 检查身份证号是否已存在
        if (residentProfile.getIdCard() != null && !residentProfile.getIdCard().isBlank()) {
            if (residentProfileRepository.findByIdCard(residentProfile.getIdCard()).isPresent()) {
                throw new IllegalArgumentException("该身份证号对应的档案已存在");
            }
        } else {
             throw new IllegalArgumentException("身份证号不能为空");
        }

        // 2. 检查关联的用户是否已有关联档案
        if (residentProfile.getUser() != null && residentProfile.getUser().getId() != null) {
            UserAccount user = userAccountRepository.findById(residentProfile.getUser().getId())
                    .orElseThrow(() -> new EntityNotFoundException("关联的用户不存在"));
            if (residentProfileRepository.findByUser(user).isPresent()) {
                throw new IllegalArgumentException("该用户已有关联的健康档案");
            }
        }

        if (residentProfile.getArchiveNo() == null || residentProfile.getArchiveNo().isBlank()) {
            residentProfile.setArchiveNo("ARCH-" + residentProfile.getIdCard());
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
