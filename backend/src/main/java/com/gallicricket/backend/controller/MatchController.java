package com.gallicricket.backend.controller;

import com.gallicricket.backend.dto.CreateMatchRequest;
import com.gallicricket.backend.dto.RecordBallRequest;
import com.gallicricket.backend.model.CricketMatch;
import com.gallicricket.backend.service.CricketScoringService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/matches")
public class MatchController {

    private final CricketScoringService scoringService;

    public MatchController(CricketScoringService scoringService) {
        this.scoringService = scoringService;
    }

    @PostMapping
    public ResponseEntity<CricketMatch> createMatch(@RequestBody CreateMatchRequest request) {
        CricketMatch match = scoringService.createMatch(request);
        return ResponseEntity.ok(match);
    }

    @GetMapping
    public ResponseEntity<List<CricketMatch>> getAllMatches() {
        return ResponseEntity.ok(scoringService.getAllMatches());
    }

    @GetMapping("/{id}")
    public ResponseEntity<CricketMatch> getMatchById(@PathVariable Long id) {
        return ResponseEntity.ok(scoringService.getMatchById(id));
    }

    @PostMapping("/{id}/ball")
    public ResponseEntity<CricketMatch> recordBall(@PathVariable Long id, @RequestBody RecordBallRequest request) {
        return ResponseEntity.ok(scoringService.recordBall(id, request));
    }

    @PostMapping("/{id}/start-second-innings")
    public ResponseEntity<CricketMatch> startSecondInnings(@PathVariable Long id) {
        return ResponseEntity.ok(scoringService.startSecondInnings(id));
    }

    @PostMapping("/{id}/undo")
    public ResponseEntity<CricketMatch> undoBall(@PathVariable Long id) {
        return ResponseEntity.ok(scoringService.undoLastBall(id));
    }

    @PostMapping("/{id}/bowler")
    public ResponseEntity<CricketMatch> changeBowler(@PathVariable Long id, @RequestBody Map<String, String> body) {
        String bowlerName = body.get("bowlerName");
        return ResponseEntity.ok(scoringService.changeBowler(id, bowlerName));
    }

    @PostMapping("/{id}/striker")
    public ResponseEntity<CricketMatch> changeStriker(@PathVariable Long id, @RequestBody Map<String, String> body) {
        String strikerName = body.get("strikerName");
        return ResponseEntity.ok(scoringService.changeStriker(id, strikerName));
    }

    @PostMapping("/{id}/batter")
    public ResponseEntity<CricketMatch> changeBatter(@PathVariable Long id, @RequestBody Map<String, String> body) {
        String role = body.getOrDefault("role", "striker");
        String batterName = body.containsKey("batterName") ? body.get("batterName") : body.get("strikerName");
        return ResponseEntity.ok(scoringService.changeBatter(id, role, batterName));
    }

    @PostMapping("/{id}/swap-strike")
    public ResponseEntity<CricketMatch> swapStrike(@PathVariable Long id) {
        return ResponseEntity.ok(scoringService.swapActiveStrike(id));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, Object>> deleteMatch(@PathVariable Long id) {
        scoringService.deleteMatch(id);
        return ResponseEntity.ok(Map.of("success", true, "message", "Match deleted successfully"));
    }

    @DeleteMapping
    public ResponseEntity<Map<String, Object>> deleteAllMatches() {
        scoringService.deleteAllMatches();
        return ResponseEntity.ok(Map.of("success", true, "message", "All matches deleted successfully"));
    }
}
