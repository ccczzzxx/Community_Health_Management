package com.community.health.config;

import com.community.health.model.UserAccount;
import com.community.health.model.enums.Role;
import com.community.health.repository.UserAccountRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
public class DataInitializer implements CommandLineRunner {

    private final UserAccountRepository userAccountRepository;
    private final PasswordEncoder passwordEncoder;

    public DataInitializer(UserAccountRepository userAccountRepository, PasswordEncoder passwordEncoder) {
        this.userAccountRepository = userAccountRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    public void run(String... args) {
        createIfMissing("admin", "admin123", "系统管理员", Role.ADMIN);
        createIfMissing("doctor", "doctor123", "社区医生", Role.DOCTOR);
        createIfMissing("resident", "resident123", "社区居民", Role.RESIDENT);
    }

    private void createIfMissing(String username, String password, String fullName, Role role) {
        if (userAccountRepository.existsByUsername(username)) {
            return;
        }
        UserAccount account = new UserAccount();
        account.setUsername(username);
        account.setPassword(passwordEncoder.encode(password));
        account.setFullName(fullName);
        account.setRole(role);
        account.setEnabled(true);
        userAccountRepository.save(account);
    }
}
