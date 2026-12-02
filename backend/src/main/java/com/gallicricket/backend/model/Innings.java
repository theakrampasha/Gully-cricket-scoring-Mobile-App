package com.gallicricket.backend.model;

import jakarta.persistence.*;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "innings")
public class Innings {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private int inningsNumber;
    private Long battingTeamId;
    private String battingTeamName;
    private Long bowlingTeamId;
    private String bowlingTeamName;

    private int totalRuns = 0;
    private int wickets = 0;
    private int legalBallsBowled = 0;

    private int wideBalls = 0;
    private int noBalls = 0;
    private int byes = 0;
    private int legByes = 0;

    private Long currentStrikerId;
    private String currentStrikerName;
    private Long currentNonStrikerId;
    private String currentNonStrikerName;
    private Long currentBowlerId;
    private String currentBowlerName;

    private boolean isCompleted = false;
    private Integer targetRuns;

    @OneToMany(cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    @JoinColumn(name = "innings_id")
    @OrderBy("id ASC")
    private List<BallEvent> ballEvents = new ArrayList<>();

    public Innings() {}

    public static Builder builder() {
        return new Builder();
    }

    public static class Builder {
        private final Innings inn = new Innings();

        public Builder inningsNumber(int num) { inn.inningsNumber = num; return this; }
        public Builder battingTeamId(Long id) { inn.battingTeamId = id; return this; }
        public Builder battingTeamName(String name) { inn.battingTeamName = name; return this; }
        public Builder bowlingTeamId(Long id) { inn.bowlingTeamId = id; return this; }
        public Builder bowlingTeamName(String name) { inn.bowlingTeamName = name; return this; }
        public Builder currentStrikerName(String name) { inn.currentStrikerName = name; return this; }
        public Builder currentNonStrikerName(String name) { inn.currentNonStrikerName = name; return this; }
        public Builder currentBowlerName(String name) { inn.currentBowlerName = name; return this; }
        public Builder targetRuns(Integer target) { inn.targetRuns = target; return this; }
        public Innings build() { return inn; }
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public int getInningsNumber() { return inningsNumber; }
    public void setInningsNumber(int inningsNumber) { this.inningsNumber = inningsNumber; }

    public Long getBattingTeamId() { return battingTeamId; }
    public void setBattingTeamId(Long battingTeamId) { this.battingTeamId = battingTeamId; }

    public String getBattingTeamName() { return battingTeamName; }
    public void setBattingTeamName(String battingTeamName) { this.battingTeamName = battingTeamName; }

    public Long getBowlingTeamId() { return bowlingTeamId; }
    public void setBowlingTeamId(Long bowlingTeamId) { this.bowlingTeamId = bowlingTeamId; }

    public String getBowlingTeamName() { return bowlingTeamName; }
    public void setBowlingTeamName(String bowlingTeamName) { this.bowlingTeamName = bowlingTeamName; }

    public int getTotalRuns() { return totalRuns; }
    public void setTotalRuns(int totalRuns) { this.totalRuns = totalRuns; }

    public int getWickets() { return wickets; }
    public void setWickets(int wickets) { this.wickets = wickets; }

    public int getLegalBallsBowled() { return legalBallsBowled; }
    public void setLegalBallsBowled(int legalBallsBowled) { this.legalBallsBowled = legalBallsBowled; }

    public int getWideBalls() { return wideBalls; }
    public void setWideBalls(int wideBalls) { this.wideBalls = wideBalls; }

    public int getNoBalls() { return noBalls; }
    public void setNoBalls(int noBalls) { this.noBalls = noBalls; }

    public int getByes() { return byes; }
    public void setByes(int byes) { this.byes = byes; }

    public int getLegByes() { return legByes; }
    public void setLegByes(int legByes) { this.legByes = legByes; }

    public Long getCurrentStrikerId() { return currentStrikerId; }
    public void setCurrentStrikerId(Long currentStrikerId) { this.currentStrikerId = currentStrikerId; }

    public String getCurrentStrikerName() { return currentStrikerName; }
    public void setCurrentStrikerName(String currentStrikerName) { this.currentStrikerName = currentStrikerName; }

    public Long getCurrentNonStrikerId() { return currentNonStrikerId; }
    public void setCurrentNonStrikerId(Long currentNonStrikerId) { this.currentNonStrikerId = currentNonStrikerId; }

    public String getCurrentNonStrikerName() { return currentNonStrikerName; }
    public void setCurrentNonStrikerName(String currentNonStrikerName) { this.currentNonStrikerName = currentNonStrikerName; }

    public Long getCurrentBowlerId() { return currentBowlerId; }
    public void setCurrentBowlerId(Long currentBowlerId) { this.currentBowlerId = currentBowlerId; }

    public String getCurrentBowlerName() { return currentBowlerName; }
    public void setCurrentBowlerName(String currentBowlerName) { this.currentBowlerName = currentBowlerName; }

    public boolean isCompleted() { return isCompleted; }
    public void setCompleted(boolean completed) { isCompleted = completed; }

    public Integer getTargetRuns() { return targetRuns; }
    public void setTargetRuns(Integer targetRuns) { this.targetRuns = targetRuns; }

    public List<BallEvent> getBallEvents() { return ballEvents; }
    public void setBallEvents(List<BallEvent> ballEvents) { this.ballEvents = ballEvents != null ? ballEvents : new ArrayList<>(); }

    public String getOversFormatted() {
        int overs = legalBallsBowled / 6;
        int balls = legalBallsBowled % 6;
        return overs + "." + balls;
    }

    public double getCurrentRunRate() {
        if (legalBallsBowled == 0) return 0.0;
        double overs = (legalBallsBowled / 6) + ((legalBallsBowled % 6) / 6.0);
        return Math.round(((double) totalRuns / overs) * 100.0) / 100.0;
    }

    public double getRequiredRunRate(int maxOvers) {
        if (targetRuns == null || isCompleted) return 0.0;
        int totalBallsInMatch = maxOvers * 6;
        int remainingBalls = totalBallsInMatch - legalBallsBowled;
        int runsNeeded = targetRuns - totalRuns;
        if (remainingBalls <= 0) return runsNeeded > 0 ? 99.9 : 0.0;
        double remainingOvers = remainingBalls / 6.0;
        return Math.round(((double) runsNeeded / remainingOvers) * 100.0) / 100.0;
    }
}
