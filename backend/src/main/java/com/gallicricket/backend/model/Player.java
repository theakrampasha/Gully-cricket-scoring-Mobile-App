package com.gallicricket.backend.model;

import com.fasterxml.jackson.annotation.JsonAlias;
import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.persistence.*;

@Entity
@Table(name = "players")
public class Player {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String name;

    private String nickname;
    private boolean isJoker = false;

    // Batting stats
    private int runsScored = 0;
    private int ballsFaced = 0;
    private int fours = 0;
    private int sixes = 0;

    @JsonProperty("isOut")
    @JsonAlias({"out", "isOut"})
    private boolean isOut = false;

    private String dismissalInfo;

    // Bowling stats
    private int ballsBowled = 0;
    private int runsConceded = 0;
    private int wicketsTaken = 0;
    private int maidens = 0;
    private int wides = 0;
    private int noBalls = 0;

    public Player() {}

    public Player(String name) {
        this.name = name;
    }

    public static Builder builder() {
        return new Builder();
    }

    public static class Builder {
        private final Player player = new Player();

        public Builder name(String name) { player.name = name; return this; }
        public Builder nickname(String nickname) { player.nickname = nickname; return this; }
        public Builder isJoker(boolean isJoker) { player.isJoker = isJoker; return this; }
        public Player build() { return player; }
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getNickname() { return nickname; }
    public void setNickname(String nickname) { this.nickname = nickname; }

    public boolean isJoker() { return isJoker; }
    public void setJoker(boolean joker) { isJoker = joker; }

    public int getRunsScored() { return runsScored; }
    public void setRunsScored(int runsScored) { this.runsScored = runsScored; }

    public int getBallsFaced() { return ballsFaced; }
    public void setBallsFaced(int ballsFaced) { this.ballsFaced = ballsFaced; }

    public int getFours() { return fours; }
    public void setFours(int fours) { this.fours = fours; }

    public int getSixes() { return sixes; }
    public void setSixes(int sixes) { this.sixes = sixes; }

    @JsonProperty("isOut")
    public boolean isOut() { return isOut; }

    @JsonProperty("isOut")
    public void setOut(boolean out) { this.isOut = out; }

    public void setIsOut(boolean isOut) { this.isOut = isOut; }

    public String getDismissalInfo() { return dismissalInfo; }
    public void setDismissalInfo(String dismissalInfo) { this.dismissalInfo = dismissalInfo; }

    public int getBallsBowled() { return ballsBowled; }
    public void setBallsBowled(int ballsBowled) { this.ballsBowled = ballsBowled; }

    public int getRunsConceded() { return runsConceded; }
    public void setRunsConceded(int runsConceded) { this.runsConceded = runsConceded; }

    public int getWicketsTaken() { return wicketsTaken; }
    public void setWicketsTaken(int wicketsTaken) { this.wicketsTaken = wicketsTaken; }

    public int getMaidens() { return maidens; }
    public void setMaidens(int maidens) { this.maidens = maidens; }

    public int getWides() { return wides; }
    public void setWides(int wides) { this.wides = wides; }

    public int getNoBalls() { return noBalls; }
    public void setNoBalls(int noBalls) { this.noBalls = noBalls; }

    public double getStrikeRate() {
        if (ballsFaced == 0) return 0.0;
        return Math.round(((double) runsScored / ballsFaced) * 10000.0) / 100.0;
    }

    public double getEconomyRate() {
        if (ballsBowled == 0) return 0.0;
        double overs = (ballsBowled / 6) + ((ballsBowled % 6) / 6.0);
        return Math.round(((double) runsConceded / overs) * 100.0) / 100.0;
    }

    public String getOversDisplay() {
        int completeOvers = ballsBowled / 6;
        int remainingBalls = ballsBowled % 6;
        return completeOvers + "." + remainingBalls;
    }
}
