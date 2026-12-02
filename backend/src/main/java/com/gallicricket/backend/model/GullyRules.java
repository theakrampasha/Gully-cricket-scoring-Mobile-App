package com.gallicricket.backend.model;

import jakarta.persistence.Embeddable;

@Embeddable
public class GullyRules {

    private boolean oneTipOneHandAllowed = true;
    private boolean lastManStanding = true;
    private boolean jokerPlayerAllowed = false;
    private boolean boxCricketRules = false;
    private boolean rooftopDirectOut = true;
    private boolean disableLbw = true;
    private int wideRuns = 1;
    private int noBallRuns = 1;
    private boolean rebowlOnWide = true;
    private boolean rebowlOnNoBall = true;
    private int maxOversPerBowler = 2;

    public GullyRules() {}

    public boolean isOneTipOneHandAllowed() { return oneTipOneHandAllowed; }
    public void setOneTipOneHandAllowed(boolean oneTipOneHandAllowed) { this.oneTipOneHandAllowed = oneTipOneHandAllowed; }

    public boolean isLastManStanding() { return lastManStanding; }
    public void setLastManStanding(boolean lastManStanding) { this.lastManStanding = lastManStanding; }

    public boolean isJokerPlayerAllowed() { return jokerPlayerAllowed; }
    public void setJokerPlayerAllowed(boolean jokerPlayerAllowed) { this.jokerPlayerAllowed = jokerPlayerAllowed; }

    public boolean isBoxCricketRules() { return boxCricketRules; }
    public void setBoxCricketRules(boolean boxCricketRules) { this.boxCricketRules = boxCricketRules; }

    public boolean isRooftopDirectOut() { return rooftopDirectOut; }
    public void setRooftopDirectOut(boolean rooftopDirectOut) { this.rooftopDirectOut = rooftopDirectOut; }

    public boolean isDisableLbw() { return disableLbw; }
    public void setDisableLbw(boolean disableLbw) { this.disableLbw = disableLbw; }

    public int getWideRuns() { return wideRuns; }
    public void setWideRuns(int wideRuns) { this.wideRuns = wideRuns; }

    public int getNoBallRuns() { return noBallRuns; }
    public void setNoBallRuns(int noBallRuns) { this.noBallRuns = noBallRuns; }

    public boolean isRebowlOnWide() { return rebowlOnWide; }
    public void setRebowlOnWide(boolean rebowlOnWide) { this.rebowlOnWide = rebowlOnWide; }

    public boolean isRebowlOnNoBall() { return rebowlOnNoBall; }
    public void setRebowlOnNoBall(boolean rebowlOnNoBall) { this.rebowlOnNoBall = rebowlOnNoBall; }

    public int getMaxOversPerBowler() { return maxOversPerBowler; }
    public void setMaxOversPerBowler(int maxOversPerBowler) { this.maxOversPerBowler = maxOversPerBowler; }
}
