package com.gallicricket.backend.dto;

import com.gallicricket.backend.model.GullyRules;
import java.util.List;

public class CreateMatchRequest {
    private String title;
    private String venue;
    private int totalOvers = 6;
    private int playersPerTeam = 6;

    private String teamAName;
    private String teamAShortCode;
    private String teamAColor;
    private List<String> teamAPlayers;

    private String teamBName;
    private String teamBShortCode;
    private String teamBColor;
    private List<String> teamBPlayers;

    private String tossWinner;
    private String tossDecision;

    private GullyRules gullyRules;

    private String strikerName;
    private String nonStrikerName;
    private String bowlerName;

    public CreateMatchRequest() {}

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getVenue() { return venue; }
    public void setVenue(String venue) { this.venue = venue; }

    public int getTotalOvers() { return totalOvers; }
    public void setTotalOvers(int totalOvers) { this.totalOvers = totalOvers; }

    public int getPlayersPerTeam() { return playersPerTeam; }
    public void setPlayersPerTeam(int playersPerTeam) { this.playersPerTeam = playersPerTeam; }

    public String getTeamAName() { return teamAName; }
    public void setTeamAName(String teamAName) { this.teamAName = teamAName; }

    public String getTeamAShortCode() { return teamAShortCode; }
    public void setTeamAShortCode(String teamAShortCode) { this.teamAShortCode = teamAShortCode; }

    public String getTeamAColor() { return teamAColor; }
    public void setTeamAColor(String teamAColor) { this.teamAColor = teamAColor; }

    public List<String> getTeamAPlayers() { return teamAPlayers; }
    public void setTeamAPlayers(List<String> teamAPlayers) { this.teamAPlayers = teamAPlayers; }

    public String getTeamBName() { return teamBName; }
    public void setTeamBName(String teamBName) { this.teamBName = teamBName; }

    public String getTeamBShortCode() { return teamBShortCode; }
    public void setTeamBShortCode(String teamBShortCode) { this.teamBShortCode = teamBShortCode; }

    public String getTeamBColor() { return teamBColor; }
    public void setTeamBColor(String teamBColor) { this.teamBColor = teamBColor; }

    public List<String> getTeamBPlayers() { return teamBPlayers; }
    public void setTeamBPlayers(List<String> teamBPlayers) { this.teamBPlayers = teamBPlayers; }

    public String getTossWinner() { return tossWinner; }
    public void setTossWinner(String tossWinner) { this.tossWinner = tossWinner; }

    public String getTossDecision() { return tossDecision; }
    public void setTossDecision(String tossDecision) { this.tossDecision = tossDecision; }

    public GullyRules getGullyRules() { return gullyRules; }
    public void setGullyRules(GullyRules gullyRules) { this.gullyRules = gullyRules; }

    public String getStrikerName() { return strikerName; }
    public void setStrikerName(String strikerName) { this.strikerName = strikerName; }

    public String getNonStrikerName() { return nonStrikerName; }
    public void setNonStrikerName(String nonStrikerName) { this.nonStrikerName = nonStrikerName; }

    public String getBowlerName() { return bowlerName; }
    public void setBowlerName(String bowlerName) { this.bowlerName = bowlerName; }
}
