package com.community.health.controller;

import com.community.health.common.ApiResponse;
import com.community.health.dto.AuthResponse;
import com.community.health.dto.LoginRequest;
import com.community.health.dto.RegisterRequest;
import com.community.health.model.UserAccount;
import com.community.health.model.enums.Role;
import com.community.health.repository.UserAccountRepository;
import com.community.health.model.ResidentProfile;
import com.community.health.repository.ResidentProfileRepository;
import com.community.health.security.JwtTokenProvider;
import jakarta.validation.Valid;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final UserAccountRepository userAccountRepository;
    private final ResidentProfileRepository residentProfileRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtTokenProvider jwtTokenProvider;

    public AuthController(UserAccountRepository userAccountRepository,
                          ResidentProfileRepository residentProfileRepository,
                          PasswordEncoder passwordEncoder,
                          AuthenticationManager authenticationManager,
                          JwtTokenProvider jwtTokenProvider) {
        this.userAccountRepository = userAccountRepository;
        this.residentProfileRepository = residentProfileRepository;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
        this.jwtTokenProvider = jwtTokenProvider;
    }

    @PostMapping("/register")
    public ApiResponse<String> register(@Valid @RequestBody RegisterRequest request) {
        if (userAccountRepository.existsByUsername(request.getUsername())) {
            throw new IllegalArgumentException("用户名已存在");
        }

        Role role = request.getRole() != null ? request.getRole() : Role.RESIDENT;

        UserAccount account = new UserAccount();
        account.setUsername(request.getUsername());
        account.setPassword(passwordEncoder.encode(request.getPassword()));
        account.setFullName(request.getFullName());
        account.setRole(role);
        account.setEnabled(true);
        userAccountRepository.save(account);

        // 如果是居民，自动创建一条空的档案记录
        if (role == Role.RESIDENT) {
            ResidentProfile profile = new ResidentProfile();
            // 以身份证号作为唯一标识
            profile.setArchiveNo("ARCH-" + request.getUsername());
            profile.setIdCard(request.getUsername());
            profile.setName(request.getFullName());
            // 其他信息待医生补充
            residentProfileRepository.save(profile);
        }

        return ApiResponse.ok("注册成功", "ok");
    }

    @PostMapping("/login")
    public ApiResponse<AuthResponse> login(@Valid @RequestBody LoginRequest request) {
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.getUsername(), request.getPassword())
        );
        
        String role = authentication.getAuthorities().stream()
                .findFirst()
                .map(a -> a.getAuthority().replace("ROLE_", ""))
                .orElse("RESIDENT");

        // 如果请求中包含了角色，进行校验
        if (request.getRole() != null && !request.getRole().isEmpty()) {
            if (!role.equals(request.getRole())) {
                 throw new IllegalArgumentException("角色不匹配，请选择正确的角色登录");
            }
        }

        String token = jwtTokenProvider.generateToken(authentication);
        return ApiResponse.ok(new AuthResponse(token, request.getUsername(), role));
    }

    @GetMapping("/me")
    public ApiResponse<Map<String, Object>> me(Authentication authentication) {
        if (authentication == null) {
            throw new IllegalArgumentException("未登录");
        }
        String role = authentication.getAuthorities().stream()
                .findFirst()
                .map(a -> a.getAuthority().replace("ROLE_", ""))
                .orElse("RESIDENT");
        return ApiResponse.ok(Map.of("username", authentication.getName(), "role", role));
    }
}
