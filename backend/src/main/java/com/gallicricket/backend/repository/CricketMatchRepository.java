package com.gallicricket.backend.repository;

import com.gallicricket.backend.model.CricketMatch;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CricketMatchRepository extends JpaRepository<CricketMatch, Long> {
    List<CricketMatch> findAllByOrderByCreatedAtDesc();
}
