package com.community.health.repository;

import com.community.health.model.ResidentProfile;
import com.community.health.model.UserAccount;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;

public interface ResidentProfileRepository extends JpaRepository<ResidentProfile, Long> {

    Optional<ResidentProfile> findByArchiveNo(String archiveNo);
    
    Optional<ResidentProfile> findByIdCard(String idCard);

    Optional<ResidentProfile> findByUser(UserAccount user);

    @Query("select r.gender, count(r.id) from ResidentProfile r group by r.gender")
    List<Object[]> countByGender();
}
