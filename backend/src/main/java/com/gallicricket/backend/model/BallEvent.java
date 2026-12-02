package com.gallicricket.backend.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "ball_events")
public class BallEvent {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private Long matchId;
    private int inningsNumber;
    private int overNumber;
    private int ballInOver;
    private boolean isLegalDelivery;

    private Long strikerId;
    private String strikerName;
    private Long nonStrikerId;
    private String nonStrikerName;
    private Long bowlerId;
    private String bowlerName;

    private int runsBatter = 0;

    @Enumerated(EnumType.STRING)
    private ExtraType extraType = ExtraType.NONE;

    private int extraRuns = 0;
    private int totalRuns = 0;
    private boolean isWicket = false;

    @Enumerated(EnumType.STRING)
    private WicketType wicketType;

    private String fielderName;
    private String outPlayerName;
    private String commentary;
    private String shotZone;
    private LocalDateTime timestamp = LocalDateTime.now();

    public BallEvent() {}

    public static Builder builder() {
        return new Builder();
    }

    public static class Builder {
        private final BallEvent e = new BallEvent();

        public Builder matchId(Long matchId) { e.matchId = matchId; return this; }
        public Builder inningsNumber(int num) { e.inningsNumber = num; return this; }
        public Builder overNumber(int num) { e.overNumber = num; return this; }
        public Builder ballInOver(int num) { e.ballInOver = num; return this; }
        public Builder isLegalDelivery(boolean isLegal) { e.isLegalDelivery = isLegal; return this; }
        public Builder strikerName(String name) { e.strikerName = name; return this; }
        public Builder nonStrikerName(String name) { e.nonStrikerName = name; return this; }
        public Builder bowlerName(String name) { e.bowlerName = name; return this; }
        public Builder runsBatter(int runs) { e.runsBatter = runs; return this; }
        public Builder extraType(ExtraType type) { e.extraType = type != null ? type : ExtraType.NONE; return this; }
        public Builder extraRuns(int runs) { e.extraRuns = runs; return this; }
        public Builder totalRuns(int runs) { e.totalRuns = runs; return this; }
        public Builder isWicket(boolean wicket) { e.isWicket = wicket; return this; }
        public Builder wicketType(WicketType type) { e.wicketType = type; return this; }
        public Builder fielderName(String name) { e.fielderName = name; return this; }
        public Builder outPlayerName(String name) { e.outPlayerName = name; return this; }
        public Builder commentary(String comm) { e.commentary = comm; return this; }
        public Builder shotZone(String zone) { e.shotZone = zone; return this; }
        public Builder timestamp(LocalDateTime ts) { e.timestamp = ts; return this; }
        public BallEvent build() { return e; }
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getMatchId() { return matchId; }
    public void setMatchId(Long matchId) { this.matchId = matchId; }

    public int getInningsNumber() { return inningsNumber; }
    public void setInningsNumber(int inningsNumber) { this.inningsNumber = inningsNumber; }

    public int getOverNumber() { return overNumber; }
    public void setOverNumber(int overNumber) { this.overNumber = overNumber; }

    public int getBallInOver() { return ballInOver; }
    public void setBallInOver(int ballInOver) { this.ballInOver = ballInOver; }

    public boolean isLegalDelivery() { return isLegalDelivery; }
    public void setLegalDelivery(boolean legalDelivery) { isLegalDelivery = legalDelivery; }

    public Long getStrikerId() { return strikerId; }
    public void setStrikerId(Long strikerId) { this.strikerId = strikerId; }

    public String getStrikerName() { return strikerName; }
    public void setStrikerName(String strikerName) { this.strikerName = strikerName; }

    public Long getNonStrikerId() { return nonStrikerId; }
    public void setNonStrikerId(Long nonStrikerId) { this.nonStrikerId = nonStrikerId; }

    public String getNonStrikerName() { return nonStrikerName; }
    public void setNonStrikerName(String nonStrikerName) { this.nonStrikerName = nonStrikerName; }

    public Long getBowlerId() { return bowlerId; }
    public void setBowlerId(Long bowlerId) { this.bowlerId = bowlerId; }

    public String getBowlerName() { return bowlerName; }
    public void setBowlerName(String bowlerName) { this.bowlerName = bowlerName; }

    public int getRunsBatter() { return runsBatter; }
    public void setRunsBatter(int runsBatter) { this.runsBatter = runsBatter; }

    public ExtraType getExtraType() { return extraType; }
    public void setExtraType(ExtraType extraType) { this.extraType = extraType != null ? extraType : ExtraType.NONE; }

    public int getExtraRuns() { return extraRuns; }
    public void setExtraRuns(int extraRuns) { this.extraRuns = extraRuns; }

    public int getTotalRuns() { return totalRuns; }
    public void setTotalRuns(int totalRuns) { this.totalRuns = totalRuns; }

    public boolean isWicket() { return isWicket; }
    public void setWicket(boolean wicket) { isWicket = wicket; }

    public WicketType getWicketType() { return wicketType; }
    public void setWicketType(WicketType wicketType) { this.wicketType = wicketType; }

    public String getFielderName() { return fielderName; }
    public void setFielderName(String fielderName) { this.fielderName = fielderName; }

    public String getOutPlayerName() { return outPlayerName; }
    public void setOutPlayerName(String outPlayerName) { this.outPlayerName = outPlayerName; }

    public String getCommentary() { return commentary; }
    public void setCommentary(String commentary) { this.commentary = commentary; }

    public String getShotZone() { return shotZone; }
    public void setShotZone(String shotZone) { this.shotZone = shotZone; }

    public LocalDateTime getTimestamp() { return timestamp; }
    public void setTimestamp(LocalDateTime timestamp) { this.timestamp = timestamp; }
}
