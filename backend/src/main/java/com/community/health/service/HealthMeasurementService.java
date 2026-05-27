package com.community.health.service;

import com.community.health.model.HealthMeasurement;
import com.community.health.repository.HealthMeasurementRepository;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Service
public class HealthMeasurementService {

    private final HealthMeasurementRepository healthMeasurementRepository;
    private final AlertService alertService;

    public HealthMeasurementService(HealthMeasurementRepository healthMeasurementRepository, AlertService alertService) {
        this.healthMeasurementRepository = healthMeasurementRepository;
        this.alertService = alertService;
    }

    public static class MetricAlertResult {
        public String level;
        public String reason;
        public String metricName;

        public MetricAlertResult(String level, String reason, String metricName) {
            this.level = level;
            this.reason = reason;
            this.metricName = metricName;
        }
    }

    public HealthMeasurement saveMeasurement(HealthMeasurement measurement) {
        if (measurement.getMeasuredAt() == null) {
            measurement.setMeasuredAt(LocalDateTime.now());
        }
        if (measurement.getSourceType() == null || measurement.getSourceType().isBlank()) {
            measurement.setSourceType("MANUAL");
        }

        List<MetricAlertResult> alertResults = analyzeHealthMeasurement(measurement);
        measurement.setAlertFlag(!alertResults.isEmpty());
        HealthMeasurement saved = healthMeasurementRepository.save(measurement);

        if (!alertResults.isEmpty()) {
            String highestLevel = determineHighestAlertLevel(alertResults);
            List<String> reasons = new ArrayList<>();
            for (MetricAlertResult result : alertResults) {
                reasons.add(result.reason);
            }
            String message = "检测指标异常: " + String.join("；", reasons);
            alertService.createAlert(saved.getResidentId(), "HEALTH_METRIC", highestLevel, message, "MEASUREMENT", saved.getId());
        }
        return saved;
    }

    public void refreshAlertFlag(HealthMeasurement measurement) {
        measurement.setAlertFlag(isAbnormal(measurement));
    }

    public boolean isAbnormal(HealthMeasurement measurement) {
        return !analyzeHealthMeasurement(measurement).isEmpty();
    }

    private String determineHighestAlertLevel(List<MetricAlertResult> results) {
        String highest = "LOW";
        for (MetricAlertResult result : results) {
            if (result.level.equals("CRITICAL")) {
                return "CRITICAL";
            } else if (result.level.equals("HIGH") && !highest.equals("CRITICAL")) {
                highest = "HIGH";
            } else if (result.level.equals("MEDIUM") && highest.equals("LOW")) {
                highest = "MEDIUM";
            }
        }
        return highest;
    }

    public List<MetricAlertResult> analyzeHealthMeasurement(HealthMeasurement measurement) {
        List<MetricAlertResult> results = new ArrayList<>();

        if (measurement.getSystolicBp() != null) {
            MetricAlertResult result = checkSystolicBp(measurement.getSystolicBp());
            if (result != null) results.add(result);
        }

        if (measurement.getDiastolicBp() != null) {
            MetricAlertResult result = checkDiastolicBp(measurement.getDiastolicBp());
            if (result != null) results.add(result);
        }

        if (measurement.getBloodSugar() != null) {
            MetricAlertResult result = checkBloodSugar(measurement.getBloodSugar());
            if (result != null) results.add(result);
        }

        if (measurement.getBloodLipid() != null) {
            MetricAlertResult result = checkBloodLipid(measurement.getBloodLipid());
            if (result != null) results.add(result);
        }

        if (measurement.getHeartRate() != null) {
            MetricAlertResult result = checkHeartRate(measurement.getHeartRate());
            if (result != null) results.add(result);
        }

        return results;
    }

    private MetricAlertResult checkSystolicBp(Integer value) {
        if (value >= 180) {
            return new MetricAlertResult("CRITICAL", "收缩压极高危(" + value + "mmHg，建议立即就医", "收缩压");
        } else if (value >= 160) {
            return new MetricAlertResult("HIGH", "收缩压2级高血压(" + value + "mmHg)", "收缩压");
        } else if (value >= 140) {
            return new MetricAlertResult("MEDIUM", "收缩压1级高血压(" + value + "mmHg)", "收缩压");
        } else if (value >= 120) {
            return new MetricAlertResult("LOW", "收缩压正常高值(" + value + "mmHg)", "收缩压");
        } else if (value < 90) {
            return new MetricAlertResult("MEDIUM", "收缩压偏低(" + value + "mmHg)", "收缩压");
        }
        return null;
    }

    private MetricAlertResult checkDiastolicBp(Integer value) {
        if (value >= 120) {
            return new MetricAlertResult("CRITICAL", "舒张压极高危(" + value + "mmHg，建议立即就医", "舒张压");
        } else if (value >= 100) {
            return new MetricAlertResult("HIGH", "舒张压2级高血压(" + value + "mmHg)", "舒张压");
        } else if (value >= 90) {
            return new MetricAlertResult("MEDIUM", "舒张压1级高血压(" + value + "mmHg)", "舒张压");
        } else if (value >= 80) {
            return new MetricAlertResult("LOW", "舒张压正常高值(" + value + "mmHg)", "舒张压");
        } else if (value < 60) {
            return new MetricAlertResult("MEDIUM", "舒张压偏低(" + value + "mmHg)", "舒张压");
        }
        return null;
    }

    private MetricAlertResult checkBloodSugar(BigDecimal value) {
        if (value.compareTo(new BigDecimal("16.7")) >= 0) {
            return new MetricAlertResult("CRITICAL", "血糖极高危(" + value + "mmol/L，建议立即就医", "血糖");
        } else if (value.compareTo(new BigDecimal("11.1")) >= 0) {
            return new MetricAlertResult("HIGH", "血糖显著升高(" + value + "mmol/L)", "血糖");
        } else if (value.compareTo(new BigDecimal("7.0")) >= 0) {
            return new MetricAlertResult("MEDIUM", "血糖偏高(" + value + "mmol/L)", "血糖");
        } else if (value.compareTo(new BigDecimal("6.1")) >= 0) {
            return new MetricAlertResult("LOW", "空腹血糖受损(" + value + "mmol/L)", "血糖");
        } else if (value.compareTo(new BigDecimal("3.9")) < 0) {
            return new MetricAlertResult("MEDIUM", "血糖偏低(" + value + "mmol/L)", "血糖");
        }
        return null;
    }

    private MetricAlertResult checkBloodLipid(BigDecimal value) {
        if (value.compareTo(new BigDecimal("7.2")) >= 0) {
            return new MetricAlertResult("CRITICAL", "血脂极高危(" + value + "mmol/L，建议立即就医", "血脂");
        } else if (value.compareTo(new BigDecimal("6.2")) >= 0) {
            return new MetricAlertResult("HIGH", "血脂显著升高(" + value + "mmol/L)", "血脂");
        } else if (value.compareTo(new BigDecimal("5.7")) >= 0) {
            return new MetricAlertResult("MEDIUM", "血脂边缘升高(" + value + "mmol/L)", "血脂");
        } else if (value.compareTo(new BigDecimal("5.2")) >= 0) {
            return new MetricAlertResult("LOW", "血脂偏高(" + value + "mmol/L)", "血脂");
        }
        return null;
    }

    private MetricAlertResult checkHeartRate(Integer value) {
        if (value >= 150) {
            return new MetricAlertResult("CRITICAL", "心率极快(" + value + "次/分，建议立即就医", "心率");
        } else if (value >= 120) {
            return new MetricAlertResult("HIGH", "心率显著增快(" + value + "次/分)", "心率");
        } else if (value >= 100) {
            return new MetricAlertResult("MEDIUM", "窦性心动过速(" + value + "次/分)", "心率");
        } else if (value >= 90) {
            return new MetricAlertResult("LOW", "心率偏快(" + value + "次/分)", "心率");
        } else if (value < 40) {
            return new MetricAlertResult("CRITICAL", "心率极慢(" + value + "次/分，建议立即就医", "心率");
        } else if (value < 50) {
            return new MetricAlertResult("HIGH", "心率显著减慢(" + value + "次/分)", "心率");
        } else if (value < 60) {
            return new MetricAlertResult("MEDIUM", "窦性心动过缓(" + value + "次/分)", "心率");
        }
        return null;
    }
}
