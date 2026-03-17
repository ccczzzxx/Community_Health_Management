package com.community.health.controller;

import com.community.health.common.ApiResponse;
import com.community.health.model.OperationLog;
import com.community.health.repository.OperationLogRepository;
import com.community.health.repository.UserAccountRepository;
import com.community.health.repository.BackupRecordRepository;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/system")
public class SystemController {

    private final OperationLogRepository operationLogRepository;
    private final UserAccountRepository userAccountRepository;
    private final BackupRecordRepository backupRecordRepository;

    public SystemController(OperationLogRepository operationLogRepository, 
                            UserAccountRepository userAccountRepository,
                            BackupRecordRepository backupRecordRepository) {
        this.operationLogRepository = operationLogRepository;
        this.userAccountRepository = userAccountRepository;
        this.backupRecordRepository = backupRecordRepository;
    }

    @GetMapping("/stats")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Map<String, Object>> systemStats() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalUsers", userAccountRepository.count());
        stats.put("totalLogs", operationLogRepository.count());
        stats.put("totalBackups", backupRecordRepository.count());
        stats.put("dbSize", "2.4 MB"); // 模拟值
        stats.put("uptime", "42 天 15 小时"); // 模拟值
        stats.put("cpuUsage", "12%"); // 模拟值
        stats.put("memoryUsage", "456 MB / 2048 MB"); // 模拟值
        return ApiResponse.ok(stats);
    }

    @GetMapping("/logs")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<List<OperationLog>> logs() {
        return ApiResponse.ok(operationLogRepository.findAll(Sort.by(Sort.Direction.DESC, "id")));
    }

    @GetMapping("/backup-guide")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Map<String, String>> backupGuide() {
        return ApiResponse.ok(Map.of(
                "backup", "mysqldump -uroot -p community_health > backup.sql",
                "restore", "mysql -uroot -p community_health < backup.sql"
        ));
    }

    @PostMapping("/backup")
    @PreAuthorize("hasRole('ADMIN')")
    @com.community.health.audit.AuditLog(module = "系统维护", action = "数据库备份")
    public ApiResponse<String> triggerBackup() {
        // 这里仅模拟备份操作
        // 实际场景应调用 Runtime.getRuntime().exec() 执行 mysqldump
        try {
            Thread.sleep(1500); // 模拟耗时
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        return ApiResponse.ok("备份任务已提交，系统将在后台执行备份。", "ok");
    }

    @PostMapping("/restore")
    @PreAuthorize("hasRole('ADMIN')")
    @com.community.health.audit.AuditLog(module = "系统维护", action = "数据库恢复")
    public ApiResponse<String> triggerRestore() {
        // 这里仅模拟恢复操作
        return ApiResponse.ok("恢复任务已提交，请勿关闭服务器。", "ok");
    }
}
