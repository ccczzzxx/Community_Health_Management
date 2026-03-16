package com.community.health.repository;

import com.community.health.model.FollowUpRecord;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface FollowUpRecordRepository extends JpaRepository<FollowUpRecord, Long> {

    List<FollowUpRecord> findByPlanIdOrderByFollowUpTimeDesc(Long planId);

    List<FollowUpRecord> findByResidentIdOrderByFollowUpTimeDesc(Long residentId);
}
