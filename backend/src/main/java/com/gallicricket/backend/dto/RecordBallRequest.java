package com.gallicricket.backend.dto;

import com.fasterxml.jackson.annotation.JsonAlias;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.gallicricket.backend.model.ExtraType;
import com.gallicricket.backend.model.WicketType;

public class RecordBallRequest {
    private int runsBatter = 0;
    private ExtraType extraType = ExtraType.NONE;
    private int extraRuns = 0;

    @JsonProperty("isWicket")
    @JsonAlias({"wicket", "isWicket"})
    private boolean isWicket = false;

    private WicketType wicketType;
    private String fielderName;
    private String shotZone;
    private String outPlayerName;
    private String nextBatterName;
    private String nextBowlerName;

    public RecordBallRequest() {}

    public int getRunsBatter() { return runsBatter; }
    public void setRunsBatter(int runsBatter) { this.runsBatter = runsBatter; }

    public ExtraType getExtraType() { return extraType; }
    public void setExtraType(ExtraType extraType) { this.extraType = extraType != null ? extraType : ExtraType.NONE; }

    public int getExtraRuns() { return extraRuns; }
    public void setExtraRuns(int extraRuns) { this.extraRuns = extraRuns; }

    @JsonProperty("isWicket")
    public boolean isWicket() {
        return isWicket || (wicketType != null && wicketType != WicketType.NONE);
    }

    @JsonProperty("isWicket")
    public void setIsWicket(boolean isWicket) {
        this.isWicket = isWicket;
    }

    public void setWicket(boolean wicket) {
        this.isWicket = wicket;
    }

    public WicketType getWicketType() { return wicketType; }
    public void setWicketType(WicketType wicketType) {
        this.wicketType = wicketType;
        if (wicketType != null && wicketType != WicketType.NONE) {
            this.isWicket = true;
        }
    }

    public String getFielderName() { return fielderName; }
    public void setFielderName(String fielderName) { this.fielderName = fielderName; }

    public String getShotZone() { return shotZone; }
    public void setShotZone(String shotZone) { this.shotZone = shotZone; }

    public String getOutPlayerName() { return outPlayerName; }
    public void setOutPlayerName(String outPlayerName) { this.outPlayerName = outPlayerName; }

    public String getNextBatterName() { return nextBatterName; }
    public void setNextBatterName(String nextBatterName) { this.nextBatterName = nextBatterName; }

    public String getNextBowlerName() { return nextBowlerName; }
    public void setNextBowlerName(String nextBowlerName) { this.nextBowlerName = nextBowlerName; }
}
