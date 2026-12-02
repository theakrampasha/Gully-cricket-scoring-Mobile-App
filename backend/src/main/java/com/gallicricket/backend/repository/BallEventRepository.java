package com.gallicricket.backend.repository;

import com.gallicricket.backend.model.BallEvent;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BallEventRepository extends JpaRepository<BallEvent, Long> {
    List<BallEvent> findByMatchIdAndInningsNumberOrderByIdDesc(Long matchId, int inningsNumber);
    List<BallEvent> findByMatchIdOrderByIdAsc(Long matchId);
}
