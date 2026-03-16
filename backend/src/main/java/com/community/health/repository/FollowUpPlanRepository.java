package com.community.health.repository;

import com.community.health.model.FollowUpPlan;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface FollowUpPlanRepository extends JpaRepository<FollowUpPlan, Long> {

    List<FollowUpPlan> findByResidentIdOrderByNextFollowUpDateAsc(Long residentId);
}
