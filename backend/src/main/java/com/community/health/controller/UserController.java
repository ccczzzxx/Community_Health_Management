package com.community.health.controller;

import com.community.health.audit.AuditLog;
import com.community.health.common.ApiResponse;
import com.community.health.model.UserAccount;
import com.community.health.model.enums.Role;
import com.community.health.repository.UserAccountRepository;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/users")
@PreAuthorize("hasRole('ADMIN')")
public class UserController {

    private final UserAccountRepository userAccountRepository;
    private final PasswordEncoder passwordEncoder;

    public UserController(UserAccountRepository userAccountRepository, PasswordEncoder passwordEncoder) {
        this.userAccountRepository = userAccountRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @GetMapping
    public ApiResponse<Page<UserAccount>> list(
            @RequestParam(required = false) String keyword,
            @PageableDefault(sort = "id", direction = Sort.Direction.DESC) Pageable pageable
    ) {
        // 简单实现，如果需要搜索可以使用 Specification 或自定义 Query
        // 这里直接返回所有
        return ApiResponse.ok(userAccountRepository.findAll(pageable));
    }

    @PutMapping("/{id}/role")
    @AuditLog(module = "用户管理", action = "修改角色")
    public ApiResponse<String> updateRole(@PathVariable Long id, @RequestParam Role role) {
        UserAccount user = userAccountRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("用户不存在"));
        user.setRole(role);
        userAccountRepository.save(user);
        return ApiResponse.ok("角色修改成功", "ok");
    }

    @PutMapping("/{id}/status")
    @AuditLog(module = "用户管理", action = "修改状态")
    public ApiResponse<String> updateStatus(@PathVariable Long id, @RequestParam Boolean enabled) {
        UserAccount user = userAccountRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("用户不存在"));
        user.setEnabled(enabled);
        userAccountRepository.save(user);
        return ApiResponse.ok("状态修改成功", "ok");
    }

    @PutMapping("/{id}/password")
    @AuditLog(module = "用户管理", action = "重置密码")
    public ApiResponse<String> resetPassword(@PathVariable Long id, @RequestBody String newPassword) {
        UserAccount user = userAccountRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("用户不存在"));
        user.setPassword(passwordEncoder.encode(newPassword));
        userAccountRepository.save(user);
        return ApiResponse.ok("密码重置成功", "ok");
    }
}
