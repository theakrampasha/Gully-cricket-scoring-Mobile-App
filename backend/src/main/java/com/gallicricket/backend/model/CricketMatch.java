package com.gallicricket.backend.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "matches")
public class CricketMatch {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String title;

    private String venue;
    private int totalOvers = 6;
    private int playersPerTeam = 6;

    @OneToOne(cascade = CascadeType.ALL)
    @JoinColumn(name = "team_a_id")
    private Team teamA;

    @OneToOne(cascade = CascadeType.ALL)
    @JoinColumn(name = "team_b_id")
    private Team teamB;

    private String tossWinner;
    private String tossDecision;

    @Enumerated(EnumType.STRING)
    private MatchStatus status = MatchStatus.NOT_STARTED;

    @Embedded
    private GullyRules gullyRules = new GullyRules();

    @OneToOne(cascade = CascadeType.ALL)
    @JoinColumn(name = "first_innings_id")
    private Innings firstInnings;

    @OneToOne(cascade = CascadeType.ALL)
    @JoinColumn(name = "second_innings_id")
    private Innings secondInnings;

    private String winnerTeam;
    private String resultMessage;
    private String playerOfTheMatch;

    private LocalDateTime createdAt = LocalDateTime.now();
    private LocalDateTime updatedAt = LocalDateTime.now();

    public CricketMatch() {}

    public static Builder builder() {
        return new Builder();
    }

    public static class Builder {
        private final CricketMatch m = new CricketMatch();

        public Builder title(String title) { m.title = title; return this; }
        public Builder venue(String venue) { m.venue = venue; return this; }
        public Builder totalOvers(int overs) { m.totalOvers = overs; return this; }
        public Builder playersPerTeam(int players) { m.playersPerTeam = players; return this; }
        public Builder teamA(Team a) { m.teamA = a; return this; }
        public Builder teamB(Team b) { m.teamB = b; return this; }
        public Builder tossWinner(String tw) { m.tossWinner = tw; return this; }
        public Builder tossDecision(String td) { m.tossDecision = td; return this; }
        public Builder status(MatchStatus status) { m.status = status; return this; }
        public Builder gullyRules(GullyRules rules) { m.gullyRules = rules != null ? rules : new GullyRules(); return this; }
        public Builder firstInnings(Innings inn1) { m.firstInnings = inn1; return this; }
        public Builder secondInnings(Innings inn2) { m.secondInnings = inn2; return this; }
        public CricketMatch build() { return m; }
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getVenue() { return venue; }
    public void setVenue(String venue) { this.venue = venue; }

    public int getTotalOvers() { return totalOvers; }
    public void setTotalOvers(int totalOvers) { this.totalOvers = totalOvers; }

    public int getPlayersPerTeam() { return playersPerTeam; }
    public void setPlayersPerTeam(int playersPerTeam) { this.playersPerTeam = playersPerTeam; }

    public Team getTeamA() { return teamA; }
    public void setTeamA(Team teamA) { this.teamA = teamA; }

    public Team getTeamB() { return teamB; }
    public void setTeamB(Team teamB) { this.teamB = teamB; }

    public String getTossWinner() { return tossWinner; }
    public void setTossWinner(String tossWinner) { this.tossWinner = tossWinner; }

    public String getTossDecision() { return tossDecision; }
    public void setTossDecision(String tossDecision) { this.tossDecision = tossDecision; }

    public MatchStatus getStatus() { return status; }
    public void setStatus(MatchStatus status) { this.status = status; }

    public GullyRules getGullyRules() { return gullyRules; }
    public void setGullyRules(GullyRules gullyRules) { this.gullyRules = gullyRules; }

    public Innings getFirstInnings() { return firstInnings; }
    public void setFirstInnings(Innings firstInnings) { this.firstInnings = firstInnings; }

    public Innings getSecondInnings() { return secondInnings; }
    public void setSecondInnings(Innings secondInnings) { this.secondInnings = secondInnings; }

    public String getWinnerTeam() { return winnerTeam; }
    public void setWinnerTeam(String winnerTeam) { this.winnerTeam = winnerTeam; }

    public String getResultMessage() { return resultMessage; }
    public void setResultMessage(String resultMessage) { this.resultMessage = resultMessage; }

    public String getPlayerOfTheMatch() { return playerOfTheMatch; }
    public void setPlayerOfTheMatch(String playerOfTheMatch) { this.playerOfTheMatch = playerOfTheMatch; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    @PreUpdate
    public void preUpdate() {
        this.updatedAt = LocalDateTime.now();
    }
}
