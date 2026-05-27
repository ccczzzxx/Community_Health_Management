package com.community.health.controller;

import com.community.health.common.ApiResponse;
import com.community.health.model.InterventionRecord;
import com.community.health.model.ResidentProfile;
import com.community.health.model.UserAccount;
import com.community.health.repository.InterventionRecordRepository;
import com.community.health.repository.ResidentProfileRepository;
import com.community.health.repository.UserAccountRepository;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/api/interventions")
public class InterventionRecordController {

    private final InterventionRecordRepository interventionRecordRepository;
    private final UserAccountRepository userAccountRepository;
    private final ResidentProfileRepository residentProfileRepository;

    public InterventionRecordController(InterventionRecordRepository interventionRecordRepository,
                                        UserAccountRepository userAccountRepository,
                                        ResidentProfileRepository residentProfileRepository) {
        this.interventionRecordRepository = interventionRecordRepository;
        this.userAccountRepository = userAccountRepository;
        this.residentProfileRepository = residentProfileRepository;
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN','PUBLIC_HEALTH_MANAGER','RESIDENT')")
    public ApiResponse<List<InterventionRecord>> list(@RequestParam(required = false) Long residentId) {
        List<InterventionRecord> list = residentId == null
                ? interventionRecordRepository.findAll(Sort.by(Sort.Direction.DESC, "interventionDate"))
                : interventionRecordRepository.findByResidentIdOrderByInterventionDateDesc(residentId);
        return ApiResponse.ok(list);
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('DOCTOR','ADMIN','PUBLIC_HEALTH_MANAGER')")
    public ApiResponse<InterventionRecord> create(@RequestBody InterventionRecord request, Authentication authentication) {
        if (request.getInterventionDate() == null) {
            request.setInterventionDate(LocalDateTime.now());
        }
        if (authentication != null) {
            UserAccount user = userAccountRepository.findByUsername(authentication.getName()).orElse(null);
            if (user != null) {
                request.setDoctorId(user.getId());
                if (request.getDoctorName() == null || request.getDoctorName().isBlank()) {
                    request.setDoctorName(user.getUsername());
                }
            }
        }
        
        if (request.getResidentId() != null) {
            ResidentProfile resident = residentProfileRepository.findById(request.getResidentId()).orElse(null);
            if (resident != null) {
                request.setResidentName(resident.getName());
            }
        }

        BigDecimal before = request.getBeforeValue() == null ? BigDecimal.ZERO : request.getBeforeValue();
        BigDecimal after = request.getAfterValue() == null ? BigDecimal.ZERO : request.getAfterValue();
        
        // 根据健康检测与预警功能的医学标准范围评估干预效果
        String level = evaluateInterventionEffectByMedicalStandard(request.getTargetMetric(), before, after);
        request.setEffectLevel(level);
        request.setAutoEvaluation(buildEvaluation(request.getTargetMetric(), before, after, level));

        return ApiResponse.ok("创建成功", interventionRecordRepository.save(request));
    }

    /**
     * 根据健康检测与预警功能的医学标准范围评估干预效果
     * 核心逻辑：比较干预前后的预警级别变化
     * @param targetMetric 目标指标名称
     * @param beforeValue 干预前数值
     * @param afterValue 干预后数值
     * @return 效果等级：EXCELLENT(效果显著)、GOOD(效果良好)、MODERATE(效果一般)、STABLE(基本稳定)、POOR(效果不佳)
     */
    private String evaluateInterventionEffectByMedicalStandard(String targetMetric, BigDecimal beforeValue, BigDecimal afterValue) {
        if (beforeValue.compareTo(BigDecimal.ZERO) == 0 || afterValue.compareTo(BigDecimal.ZERO) == 0) {
            return "STABLE";
        }
        
        // 获取干预前后的预警级别
        String beforeLevel = getAlertLevel(targetMetric, beforeValue);
        String afterLevel = getAlertLevel(targetMetric, afterValue);
        
        // 将预警级别转换为数值进行比较（数值越小表示越健康）
        int beforeScore = levelToScore(beforeLevel);
        int afterScore = levelToScore(afterLevel);
        
        // 计算级别改善程度
        int improvement = beforeScore - afterScore;
        
        // 根据级别变化判断效果
        if (improvement >= 2) {
            return "EXCELLENT"; // 跨越两个级别，效果显著
        } else if (improvement == 1) {
            return "GOOD";      // 改善一个级别，效果良好
        } else if (improvement == 0) {
            // 级别未变，进一步判断数值变化趋势
            boolean isBeneficialDirection = isMovingTowardsNormal(targetMetric, beforeValue, afterValue);
            if (isBeneficialDirection) {
                return "MODERATE"; // 向正常方向改善，效果一般
            } else {
                return "STABLE";   // 基本稳定
            }
        } else if (improvement == -1) {
            return "POOR";        // 恶化一个级别，效果不佳
        } else {
            return "POOR";        // 跨越恶化，效果差
        }
    }
    
    /**
     * 根据医学标准获取指标的预警级别
     * 与HealthMeasurementService中的预警判定标准保持一致
     */
    private String getAlertLevel(String targetMetric, BigDecimal value) {
        if (targetMetric == null || value == null) {
            return "NORMAL";
        }
        
        String metric = targetMetric.toLowerCase();
        
        // 收缩压预警级别
        if (metric.contains("收缩压")) {
            int val = value.intValue();
            if (val >= 180) return "CRITICAL";
            if (val >= 160) return "HIGH";
            if (val >= 140) return "MEDIUM";
            if (val >= 120) return "LOW";
            if (val < 90) return "MEDIUM";
            return "NORMAL";
        }
        
        // 舒张压预警级别
        if (metric.contains("舒张压")) {
            int val = value.intValue();
            if (val >= 120) return "CRITICAL";
            if (val >= 100) return "HIGH";
            if (val >= 90) return "MEDIUM";
            if (val >= 80) return "LOW";
            if (val < 60) return "MEDIUM";
            return "NORMAL";
        }
        
        // 空腹血糖预警级别
        if (metric.contains("血糖")) {
            if (value.compareTo(new BigDecimal("16.7")) >= 0) return "CRITICAL";
            if (value.compareTo(new BigDecimal("11.1")) >= 0) return "HIGH";
            if (value.compareTo(new BigDecimal("7.0")) >= 0) return "MEDIUM";
            if (value.compareTo(new BigDecimal("6.1")) >= 0) return "LOW";
            if (value.compareTo(new BigDecimal("3.9")) < 0) return "MEDIUM";
            return "NORMAL";
        }
        
        // 血脂预警级别
        if (metric.contains("血脂") || metric.contains("胆固醇")) {
            if (value.compareTo(new BigDecimal("7.2")) >= 0) return "CRITICAL";
            if (value.compareTo(new BigDecimal("6.2")) >= 0) return "HIGH";
            if (value.compareTo(new BigDecimal("5.7")) >= 0) return "MEDIUM";
            if (value.compareTo(new BigDecimal("5.2")) >= 0) return "LOW";
            return "NORMAL";
        }
        
        // 心率预警级别
        if (metric.contains("心率")) {
            int val = value.intValue();
            if (val >= 150) return "CRITICAL";
            if (val >= 120) return "HIGH";
            if (val >= 100) return "MEDIUM";
            if (val >= 90) return "LOW";
            if (val < 40) return "CRITICAL";
            if (val < 50) return "HIGH";
            if (val < 60) return "MEDIUM";
            return "NORMAL";
        }
        
        return "NORMAL";
    }
    
    /**
     * 将预警级别转换为数值分数（数值越小表示越健康）
     */
    private int levelToScore(String level) {
        return switch (level) {
            case "CRITICAL" -> 4;  // 极高危
            case "HIGH" -> 3;      // 高风险
            case "MEDIUM" -> 2;    // 中风险
            case "LOW" -> 1;       // 低风险
            default -> 0;          // 正常
        };
    }
    
    /**
     * 判断数值是否向正常范围方向改善
     */
    private boolean isMovingTowardsNormal(String targetMetric, BigDecimal beforeValue, BigDecimal afterValue) {
        if (targetMetric == null) {
            return true;
        }
        
        String metric = targetMetric.toLowerCase();
        
        // 对于血压、血糖、血脂等指标，数值下降通常表示改善
        if (metric.contains("压") || metric.contains("血糖") || metric.contains("血脂") 
            || metric.contains("胆固醇") || metric.contains("甘油三酯")) {
            return afterValue.compareTo(beforeValue) < 0;
        }
        
        // 对于心率，需要判断是偏快还是偏慢
        if (metric.contains("心率")) {
            // 如果干预前心率>89（偏快），下降表示改善
            if (beforeValue.compareTo(new BigDecimal("89")) > 0) {
                return afterValue.compareTo(beforeValue) < 0;
            }
            // 如果干预前心率<60（偏慢），上升表示改善
            if (beforeValue.compareTo(new BigDecimal("60")) < 0) {
                return afterValue.compareTo(beforeValue) > 0;
            }
            return true; // 在正常范围内，认为稳定
        }
        
        return true;
    }

    private String buildEvaluation(String metric, BigDecimal before, BigDecimal after, String level) {
        String trend = switch (level) {
            case "EXCELLENT" -> "效果显著";
            case "GOOD" -> "效果良好";
            case "MODERATE" -> "效果一般";
            case "POOR" -> "效果不佳，建议调整干预方案";
            default -> "基本稳定";
        };
        
        BigDecimal delta = after.subtract(before);
        BigDecimal changeRate = before.compareTo(BigDecimal.ZERO) != 0 
            ? delta.divide(before, 4, BigDecimal.ROUND_HALF_UP).multiply(new BigDecimal("100")) 
            : BigDecimal.ZERO;
        
        String direction = delta.compareTo(BigDecimal.ZERO) < 0 ? "下降" : (delta.compareTo(BigDecimal.ZERO) > 0 ? "上升" : "持平");
        
        return String.format("目标指标[%s]：干预前 %s，干预后 %s，变化%s（%s%%）。%s。", 
            metric, before.toPlainString(), after.toPlainString(), direction, changeRate.toPlainString(), trend);
    }
}
