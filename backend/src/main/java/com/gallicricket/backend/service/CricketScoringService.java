package com.gallicricket.backend.service;

import com.gallicricket.backend.dto.CreateMatchRequest;
import com.gallicricket.backend.dto.RecordBallRequest;
import com.gallicricket.backend.model.*;
import com.gallicricket.backend.repository.BallEventRepository;
import com.gallicricket.backend.repository.CricketMatchRepository;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;

@Service
public class CricketScoringService {

    private final CricketMatchRepository matchRepository;
    private final BallEventRepository ballRepository;
    private final CommentaryGenerator commentaryGenerator;
    private final SimpMessagingTemplate messagingTemplate;

    public CricketScoringService(CricketMatchRepository matchRepository,
                                 BallEventRepository ballRepository,
                                 CommentaryGenerator commentaryGenerator,
                                 SimpMessagingTemplate messagingTemplate) {
        this.matchRepository = matchRepository;
        this.ballRepository = ballRepository;
        this.commentaryGenerator = commentaryGenerator;
        this.messagingTemplate = messagingTemplate;
    }

    @Transactional
    public CricketMatch createMatch(CreateMatchRequest req) {
        GullyRules rules = req.getGullyRules() != null ? req.getGullyRules() : new GullyRules();

        // Build Team A
        Team teamA = Team.builder()
                .name(req.getTeamAName() != null ? req.getTeamAName() : "Street Strikers")
                .shortCode(req.getTeamAShortCode() != null ? req.getTeamAShortCode() : "STR")
                .themeColor(req.getTeamAColor() != null ? req.getTeamAColor() : "#10B981")
                .players(new ArrayList<>())
                .build();

        List<String> aPlayerNames = req.getTeamAPlayers() != null && !req.getTeamAPlayers().isEmpty()
                ? req.getTeamAPlayers()
                : List.of("Chintu (C)", "Bunty", "Bittu", "Rocky", "Sonu", "Karan");

        for (String pName : aPlayerNames) {
            teamA.getPlayers().add(Player.builder().name(pName).build());
        }

        // Build Team B
        Team teamB = Team.builder()
                .name(req.getTeamBName() != null ? req.getTeamBName() : "Galli Blasters")
                .shortCode(req.getTeamBShortCode() != null ? req.getTeamBShortCode() : "BLA")
                .themeColor(req.getTeamBColor() != null ? req.getTeamBColor() : "#F59E0B")
                .players(new ArrayList<>())
                .build();

        List<String> bPlayerNames = req.getTeamBPlayers() != null && !req.getTeamBPlayers().isEmpty()
                ? req.getTeamBPlayers()
                : List.of("Sharma Ji (C)", "Guddu", "Pappu", "Cheeku", "Monu", "Arjun");

        for (String pName : bPlayerNames) {
            teamB.getPlayers().add(Player.builder().name(pName).build());
        }

        // Determine batting first based on toss
        boolean teamABatsFirst = true;
        String tossWin = req.getTossWinner() != null ? req.getTossWinner() : "TEAM_A";
        String tossDec = req.getTossDecision() != null ? req.getTossDecision() : "BAT";

        if (tossWin.equalsIgnoreCase("TEAM_A")) {
            teamABatsFirst = tossDec.equalsIgnoreCase("BAT");
        } else {
            teamABatsFirst = tossDec.equalsIgnoreCase("BOWL");
        }

        Team battingTeam = teamABatsFirst ? teamA : teamB;
        Team bowlingTeam = teamABatsFirst ? teamB : teamA;

        String striker = req.getStrikerName() != null ? req.getStrikerName() : battingTeam.getPlayers().get(0).getName();
        String nonStriker = req.getNonStrikerName() != null ? req.getNonStrikerName()
                : (battingTeam.getPlayers().size() > 1 ? battingTeam.getPlayers().get(1).getName() : striker);
        String bowler = req.getBowlerName() != null ? req.getBowlerName() : bowlingTeam.getPlayers().get(0).getName();

        Innings inn1 = Innings.builder()
                .inningsNumber(1)
                .battingTeamId(battingTeam.getId())
                .battingTeamName(battingTeam.getName())
                .bowlingTeamId(bowlingTeam.getId())
                .bowlingTeamName(bowlingTeam.getName())
                .currentStrikerName(striker)
                .currentNonStrikerName(nonStriker)
                .currentBowlerName(bowler)
                .build();

        CricketMatch match = CricketMatch.builder()
                .title(req.getTitle() != null ? req.getTitle() : "Galli Premier League")
                .venue(req.getVenue() != null ? req.getVenue() : "Main Street Turf")
                .totalOvers(req.getTotalOvers() > 0 ? req.getTotalOvers() : 6)
                .playersPerTeam(Math.max(teamA.getPlayers().size(), teamB.getPlayers().size()))
                .teamA(teamA)
                .teamB(teamB)
                .tossWinner(tossWin.equalsIgnoreCase("TEAM_A") ? teamA.getName() : teamB.getName())
                .tossDecision(tossDec)
                .status(MatchStatus.FIRST_INNINGS)
                .gullyRules(rules)
                .firstInnings(inn1)
                .build();

        CricketMatch saved = matchRepository.save(match);
        broadcastMatchUpdate(saved);
        return saved;
    }

    @Transactional
    public CricketMatch recordBall(Long matchId, RecordBallRequest req) {
        CricketMatch match = matchRepository.findById(matchId)
                .orElseThrow(() -> new RuntimeException("Match not found with id " + matchId));

        if (match.getStatus() == MatchStatus.COMPLETED) {
            return match;
        }

        Innings currentInnings = (match.getStatus() == MatchStatus.SECOND_INNINGS)
                ? match.getSecondInnings()
                : match.getFirstInnings();

        if (currentInnings == null || currentInnings.isCompleted()) {
            return match;
        }

        // Determine if legal delivery
        boolean isLegal = (req.getExtraType() != ExtraType.WIDE && req.getExtraType() != ExtraType.NO_BALL);
        int totalBallRuns = req.getRunsBatter() + req.getExtraRuns();

        // Find active batter & bowler in team players list
        Team battingTeam = currentInnings.getBattingTeamName().equals(match.getTeamA().getName())
                ? match.getTeamA() : match.getTeamB();
        Team bowlingTeam = currentInnings.getBowlingTeamName().equals(match.getTeamA().getName())
                ? match.getTeamA() : match.getTeamB();

        Player striker = findPlayer(battingTeam, currentInnings.getCurrentStrikerName());
        Player nonStriker = findPlayer(battingTeam, currentInnings.getCurrentNonStrikerName());
        Player bowler = findPlayer(bowlingTeam, currentInnings.getCurrentBowlerName());

        // Update Batsman
        if (striker != null) {
            if (isLegal || req.getExtraType() == ExtraType.NO_BALL) {
                striker.setBallsFaced(striker.getBallsFaced() + 1);
            }
            if (req.getExtraType() == ExtraType.NONE || req.getExtraType() == ExtraType.NO_BALL) {
                striker.setRunsScored(striker.getRunsScored() + req.getRunsBatter());
                if (req.getRunsBatter() == 4) striker.setFours(striker.getFours() + 1);
                if (req.getRunsBatter() >= 6) striker.setSixes(striker.getSixes() + 1);
            }
        }

        boolean isWicketDelivery = req.isWicket() || (req.getWicketType() != null && req.getWicketType() != WicketType.NONE);

        // Update Bowler
        if (bowler != null) {
            if (isLegal) {
                bowler.setBallsBowled(bowler.getBallsBowled() + 1);
            }
            int runsConcededOnBall = req.getRunsBatter();
            if (req.getExtraType() == ExtraType.WIDE) {
                bowler.setWides(bowler.getWides() + 1);
                runsConcededOnBall += req.getExtraRuns();
            } else if (req.getExtraType() == ExtraType.NO_BALL) {
                bowler.setNoBalls(bowler.getNoBalls() + 1);
                runsConcededOnBall += req.getExtraRuns();
            }
            bowler.setRunsConceded(bowler.getRunsConceded() + runsConcededOnBall);

            if (isWicketDelivery && req.getWicketType() != WicketType.RUN_OUT
                    && req.getWicketType() != WicketType.RETIRED_HURT) {
                bowler.setWicketsTaken(bowler.getWicketsTaken() + 1);
            }
        }

        // Update Innings
        currentInnings.setTotalRuns(currentInnings.getTotalRuns() + totalBallRuns);

        if (req.getExtraType() == ExtraType.WIDE) currentInnings.setWideBalls(currentInnings.getWideBalls() + 1);
        if (req.getExtraType() == ExtraType.NO_BALL) currentInnings.setNoBalls(currentInnings.getNoBalls() + 1);
        if (req.getExtraType() == ExtraType.BYE) currentInnings.setByes(currentInnings.getByes() + req.getExtraRuns());
        if (req.getExtraType() == ExtraType.LEG_BYE) currentInnings.setLegByes(currentInnings.getLegByes() + req.getExtraRuns());

        int currentBallInOver = isLegal ? (currentInnings.getLegalBallsBowled() % 6) + 1 : (currentInnings.getLegalBallsBowled() % 6);
        int currentOverNumber = currentInnings.getLegalBallsBowled() / 6;

        if (isLegal) {
            currentInnings.setLegalBallsBowled(currentInnings.getLegalBallsBowled() + 1);
        }

        // Handle Wicket
        if (isWicketDelivery) {
            currentInnings.setWickets(currentInnings.getWickets() + 1);
            Player dismissedPlayer = (req.getOutPlayerName() != null && req.getOutPlayerName().trim().equalsIgnoreCase(currentInnings.getCurrentNonStrikerName() != null ? currentInnings.getCurrentNonStrikerName().trim() : ""))
                    ? nonStriker : striker;

            if (dismissedPlayer != null) {
                dismissedPlayer.setOut(true);
                String dismissalDetail = buildDismissalString(req.getWicketType(), bowler != null ? bowler.getName() : null, req.getFielderName());
                dismissedPlayer.setDismissalInfo(dismissalDetail);
            }

            // Bring in next batter: use req.getNextBatterName() if provided and not out, otherwise auto-select next available from roster
            String nextBatter = req.getNextBatterName();
            if (nextBatter != null && !nextBatter.isBlank()) {
                Player p = findPlayer(battingTeam, nextBatter);
                if (p == null || p.isOut()) {
                    nextBatter = null;
                }
            }
            if (nextBatter == null || nextBatter.isBlank()) {
                String partnerName = (dismissedPlayer == nonStriker)
                        ? (striker != null ? striker.getName() : null)
                        : (nonStriker != null ? nonStriker.getName() : null);
                nextBatter = findNextAvailableBatter(battingTeam, partnerName, partnerName, dismissedPlayer != null ? dismissedPlayer.getName() : null);
            }

            if (dismissedPlayer == nonStriker) {
                currentInnings.setCurrentNonStrikerName(nextBatter);
            } else {
                currentInnings.setCurrentStrikerName(nextBatter);
            }
        }

        // Create BallEvent record
        BallEvent event = BallEvent.builder()
                .matchId(match.getId())
                .inningsNumber(currentInnings.getInningsNumber())
                .overNumber(currentOverNumber)
                .ballInOver(currentBallInOver)
                .isLegalDelivery(isLegal)
                .strikerName(currentInnings.getCurrentStrikerName())
                .nonStrikerName(currentInnings.getCurrentNonStrikerName())
                .bowlerName(currentInnings.getCurrentBowlerName())
                .runsBatter(req.getRunsBatter())
                .extraType(req.getExtraType())
                .extraRuns(req.getExtraRuns())
                .totalRuns(totalBallRuns)
                .isWicket(isWicketDelivery)
                .wicketType(req.getWicketType())
                .fielderName(req.getFielderName())
                .outPlayerName(req.getOutPlayerName())
                .shotZone(req.getShotZone())
                .timestamp(LocalDateTime.now())
                .build();

        event.setCommentary(commentaryGenerator.generate(event));
        currentInnings.getBallEvents().add(event);

        // Strike rotation on odd runs (1, 3, 5)
        if (req.getRunsBatter() % 2 != 0 || (req.getExtraType() == ExtraType.BYE && req.getExtraRuns() % 2 != 0)) {
            swapStrike(currentInnings);
        }

        // End of over check
        boolean overEnded = isLegal && (currentInnings.getLegalBallsBowled() % 6 == 0);
        if (overEnded) {
            swapStrike(currentInnings); // strike rotates at the end of each over
            if (req.getNextBowlerName() != null && !req.getNextBowlerName().isBlank()) {
                currentInnings.setCurrentBowlerName(req.getNextBowlerName());
            }
        }

        // Check Innings/Match conclusion conditions
        checkMatchProgress(match, currentInnings);
        sanitizeActiveBatters(currentInnings, battingTeam, match.getGullyRules());

        CricketMatch saved = matchRepository.save(match);
        broadcastMatchUpdate(saved);
        return saved;
    }

    private void checkMatchProgress(CricketMatch match, Innings currentInnings) {
        int maxBalls = match.getTotalOvers() * 6;
        Team battingTeam = currentInnings.getBattingTeamName().equals(match.getTeamA().getName())
                ? match.getTeamA() : match.getTeamB();
        int totalBatters = (battingTeam != null && battingTeam.getPlayers() != null && !battingTeam.getPlayers().isEmpty())
                ? battingTeam.getPlayers().size() : match.getPlayersPerTeam();
        boolean lastManStanding = match.getGullyRules() != null && match.getGullyRules().isLastManStanding();
        int maxWickets = lastManStanding ? totalBatters : Math.max(1, totalBatters - 1);

        boolean inningsDone = (currentInnings.getLegalBallsBowled() >= maxBalls)
                || (currentInnings.getWickets() >= maxWickets);

        if (currentInnings.getInningsNumber() == 1) {
            if (inningsDone) {
                currentInnings.setCompleted(true);
                int target = currentInnings.getTotalRuns() + 1;

                // Prepare 2nd Innings
                Team chaserTeam = currentInnings.getBattingTeamName().equals(match.getTeamA().getName())
                        ? match.getTeamB() : match.getTeamA();
                Team defendingTeam = currentInnings.getBattingTeamName().equals(match.getTeamA().getName())
                        ? match.getTeamA() : match.getTeamB();

                String striker = chaserTeam.getPlayers().get(0).getName();
                String nonStriker = chaserTeam.getPlayers().size() > 1
                        ? chaserTeam.getPlayers().get(1).getName() : striker;
                String bowler = defendingTeam.getPlayers().get(0).getName();

                Innings inn2 = Innings.builder()
                        .inningsNumber(2)
                        .battingTeamId(chaserTeam.getId())
                        .battingTeamName(chaserTeam.getName())
                        .bowlingTeamId(defendingTeam.getId())
                        .bowlingTeamName(defendingTeam.getName())
                        .currentStrikerName(striker)
                        .currentNonStrikerName(nonStriker)
                        .currentBowlerName(bowler)
                        .targetRuns(target)
                        .build();

                match.setSecondInnings(inn2);
                match.setStatus(MatchStatus.INNINGS_BREAK);
            }
        } else {
            // 2nd Innings Target Chase check
            int target = currentInnings.getTargetRuns() != null ? currentInnings.getTargetRuns() : (match.getFirstInnings().getTotalRuns() + 1);

            if (currentInnings.getTotalRuns() >= target) {
                // Chasing team won!
                currentInnings.setCompleted(true);
                match.setStatus(MatchStatus.COMPLETED);
                int wicketsLeft = maxWickets - currentInnings.getWickets();
                match.setWinnerTeam(currentInnings.getBattingTeamName());
                match.setResultMessage(currentInnings.getBattingTeamName() + " won by " + wicketsLeft + " wicket" + (wicketsLeft == 1 ? "" : "s") + "!");
                decidePlayerOfTheMatch(match);
            } else if (inningsDone) {
                currentInnings.setCompleted(true);
                match.setStatus(MatchStatus.COMPLETED);
                if (currentInnings.getTotalRuns() == (target - 1)) {
                    match.setStatus(MatchStatus.TIED);
                    match.setResultMessage("Match TIED! What an absolute thriller on the street!");
                } else {
                    int runDiff = (target - 1) - currentInnings.getTotalRuns();
                    match.setWinnerTeam(currentInnings.getBowlingTeamName());
                    match.setResultMessage(currentInnings.getBowlingTeamName() + " won by " + runDiff + " run" + (runDiff == 1 ? "" : "s") + "!");
                }
                decidePlayerOfTheMatch(match);
            }
        }
    }

    private void decidePlayerOfTheMatch(CricketMatch match) {
        List<Player> allPlayers = new ArrayList<>();
        allPlayers.addAll(match.getTeamA().getPlayers());
        allPlayers.addAll(match.getTeamB().getPlayers());

        Player best = null;
        double maxPoints = -1;

        for (Player p : allPlayers) {
            double pts = (p.getRunsScored() * 1.0)
                    + (p.getSixes() * 2.0)
                    + (p.getFours() * 1.0)
                    + (p.getWicketsTaken() * 25.0)
                    + (p.getMaidens() * 15.0);
            if (pts > maxPoints) {
                maxPoints = pts;
                best = p;
            }
        }

        if (best != null) {
            match.setPlayerOfTheMatch(best.getName());
        }
    }

    @Transactional
    public CricketMatch undoLastBall(Long matchId) {
        CricketMatch match = matchRepository.findById(matchId)
                .orElseThrow(() -> new RuntimeException("Match not found"));

        Innings currentInnings = (match.getSecondInnings() != null && !match.getSecondInnings().getBallEvents().isEmpty())
                ? match.getSecondInnings() : match.getFirstInnings();

        if (currentInnings == null || currentInnings.getBallEvents().isEmpty()) {
            return match;
        }

        // Remove last ball event
        List<BallEvent> events = currentInnings.getBallEvents();
        BallEvent lastBall = events.remove(events.size() - 1);
        ballRepository.delete(lastBall);

        // Reset match stats and replay all remaining balls
        rebuildInningsFromEvents(match);

        CricketMatch saved = matchRepository.save(match);
        broadcastMatchUpdate(saved);
        return saved;
    }

    private void rebuildInningsFromEvents(CricketMatch match) {
        // Reset player stats
        for (Player p : match.getTeamA().getPlayers()) resetPlayerStats(p);
        for (Player p : match.getTeamB().getPlayers()) resetPlayerStats(p);

        // Reset first innings
        Innings inn1 = match.getFirstInnings();
        if (inn1 != null) {
            resetInningsCounters(inn1);
            List<BallEvent> b1 = new ArrayList<>(inn1.getBallEvents());
            inn1.getBallEvents().clear();
            for (BallEvent ev : b1) {
                reapplyBall(match, inn1, ev);
            }
            Team battingTeam1 = inn1.getBattingTeamName().equals(match.getTeamA().getName()) ? match.getTeamA() : match.getTeamB();
            if (!b1.isEmpty()) {
                BallEvent last = b1.get(b1.size() - 1);
                String s = last.getStrikerName();
                String ns = last.getNonStrikerName();
                if (last.getRunsBatter() % 2 != 0 || (last.getExtraType() == ExtraType.BYE && last.getExtraRuns() % 2 != 0)) {
                    String tmp = s; s = ns; ns = tmp;
                }
                if (last.isLegalDelivery() && (inn1.getLegalBallsBowled() % 6 == 0)) {
                    String tmp = s; s = ns; ns = tmp;
                }
                inn1.setCurrentStrikerName(s);
                inn1.setCurrentNonStrikerName(ns);
                inn1.setCurrentBowlerName(last.getBowlerName());
            } else if (battingTeam1 != null && battingTeam1.getPlayers() != null && !battingTeam1.getPlayers().isEmpty()) {
                inn1.setCurrentStrikerName(battingTeam1.getPlayers().get(0).getName());
                inn1.setCurrentNonStrikerName(battingTeam1.getPlayers().size() > 1 ? battingTeam1.getPlayers().get(1).getName() : null);
            }
            sanitizeActiveBatters(inn1, battingTeam1, match.getGullyRules());
        }

        // Reset second innings
        Innings inn2 = match.getSecondInnings();
        if (inn2 != null) {
            resetInningsCounters(inn2);
            List<BallEvent> b2 = new ArrayList<>(inn2.getBallEvents());
            inn2.getBallEvents().clear();
            for (BallEvent ev : b2) {
                reapplyBall(match, inn2, ev);
            }
            Team battingTeam2 = inn2.getBattingTeamName().equals(match.getTeamA().getName()) ? match.getTeamA() : match.getTeamB();
            if (!b2.isEmpty()) {
                BallEvent last = b2.get(b2.size() - 1);
                String s = last.getStrikerName();
                String ns = last.getNonStrikerName();
                if (last.getRunsBatter() % 2 != 0 || (last.getExtraType() == ExtraType.BYE && last.getExtraRuns() % 2 != 0)) {
                    String tmp = s; s = ns; ns = tmp;
                }
                if (last.isLegalDelivery() && (inn2.getLegalBallsBowled() % 6 == 0)) {
                    String tmp = s; s = ns; ns = tmp;
                }
                inn2.setCurrentStrikerName(s);
                inn2.setCurrentNonStrikerName(ns);
                inn2.setCurrentBowlerName(last.getBowlerName());
            } else if (battingTeam2 != null && battingTeam2.getPlayers() != null && !battingTeam2.getPlayers().isEmpty()) {
                inn2.setCurrentStrikerName(battingTeam2.getPlayers().get(0).getName());
                inn2.setCurrentNonStrikerName(battingTeam2.getPlayers().size() > 1 ? battingTeam2.getPlayers().get(1).getName() : null);
            }
            sanitizeActiveBatters(inn2, battingTeam2, match.getGullyRules());
        }
    }

    private void resetPlayerStats(Player p) {
        p.setRunsScored(0);
        p.setBallsFaced(0);
        p.setFours(0);
        p.setSixes(0);
        p.setOut(false);
        p.setDismissalInfo(null);
        p.setBallsBowled(0);
        p.setRunsConceded(0);
        p.setWicketsTaken(0);
        p.setMaidens(0);
        p.setWides(0);
        p.setNoBalls(0);
    }

    private void resetInningsCounters(Innings inn) {
        inn.setTotalRuns(0);
        inn.setWickets(0);
        inn.setLegalBallsBowled(0);
        inn.setWideBalls(0);
        inn.setNoBalls(0);
        inn.setByes(0);
        inn.setLegByes(0);
        inn.setCompleted(false);
    }

    private void reapplyBall(CricketMatch match, Innings inn, BallEvent ev) {
        inn.getBallEvents().add(ev);
        inn.setTotalRuns(inn.getTotalRuns() + ev.getTotalRuns());
        if (ev.isLegalDelivery()) {
            inn.setLegalBallsBowled(inn.getLegalBallsBowled() + 1);
        }
        if (ev.isWicket()) {
            inn.setWickets(inn.getWickets() + 1);
        }
        if (ev.getExtraType() == ExtraType.WIDE) inn.setWideBalls(inn.getWideBalls() + 1);
        if (ev.getExtraType() == ExtraType.NO_BALL) inn.setNoBalls(inn.getNoBalls() + 1);

        Team battingTeam = inn.getBattingTeamName().equals(match.getTeamA().getName()) ? match.getTeamA() : match.getTeamB();
        Team bowlingTeam = inn.getBowlingTeamName().equals(match.getTeamA().getName()) ? match.getTeamA() : match.getTeamB();

        Player striker = findPlayer(battingTeam, ev.getStrikerName());
        Player bowler = findPlayer(bowlingTeam, ev.getBowlerName());

        if (striker != null) {
            if (ev.isLegalDelivery() || ev.getExtraType() == ExtraType.NO_BALL) {
                striker.setBallsFaced(striker.getBallsFaced() + 1);
            }
            if (ev.getExtraType() == ExtraType.NONE || ev.getExtraType() == ExtraType.NO_BALL) {
                striker.setRunsScored(striker.getRunsScored() + ev.getRunsBatter());
                if (ev.getRunsBatter() == 4) striker.setFours(striker.getFours() + 1);
                if (ev.getRunsBatter() >= 6) striker.setSixes(striker.getSixes() + 1);
            }
            if (ev.isWicket()) {
                striker.setOut(true);
            }
        }

        if (bowler != null) {
            if (ev.isLegalDelivery()) bowler.setBallsBowled(bowler.getBallsBowled() + 1);
            bowler.setRunsConceded(bowler.getRunsConceded() + ev.getTotalRuns());
            if (ev.isWicket() && ev.getWicketType() != WicketType.RUN_OUT) {
                bowler.setWicketsTaken(bowler.getWicketsTaken() + 1);
            }
        }
    }

    @Transactional
    public CricketMatch startSecondInnings(Long matchId) {
        CricketMatch match = matchRepository.findById(matchId)
                .orElseThrow(() -> new RuntimeException("Match not found"));
        if (match.getSecondInnings() == null) {
            int target = (match.getFirstInnings() != null ? match.getFirstInnings().getTotalRuns() : 0) + 1;
            Team chaserTeam = (match.getFirstInnings() != null && match.getFirstInnings().getBattingTeamName().equals(match.getTeamA().getName()))
                    ? match.getTeamB() : match.getTeamA();
            Team defendingTeam = (match.getFirstInnings() != null && match.getFirstInnings().getBattingTeamName().equals(match.getTeamA().getName()))
                    ? match.getTeamA() : match.getTeamB();

            String striker = chaserTeam.getPlayers().get(0).getName();
            String nonStriker = chaserTeam.getPlayers().size() > 1
                    ? chaserTeam.getPlayers().get(1).getName() : striker;
            String bowler = defendingTeam.getPlayers().get(0).getName();

            Innings inn2 = Innings.builder()
                    .inningsNumber(2)
                    .battingTeamId(chaserTeam.getId())
                    .battingTeamName(chaserTeam.getName())
                    .bowlingTeamId(defendingTeam.getId())
                    .bowlingTeamName(defendingTeam.getName())
                    .currentStrikerName(striker)
                    .currentNonStrikerName(nonStriker)
                    .currentBowlerName(bowler)
                    .targetRuns(target)
                    .build();

            match.setSecondInnings(inn2);
        }
        match.setStatus(MatchStatus.SECOND_INNINGS);
        match = matchRepository.save(match);
        broadcastMatchUpdate(match);
        return match;
    }

    @Transactional
    public CricketMatch changeBowler(Long matchId, String newBowlerName) {
        CricketMatch match = matchRepository.findById(matchId).orElseThrow();
        Innings current = (match.getStatus() == MatchStatus.SECOND_INNINGS) ? match.getSecondInnings() : match.getFirstInnings();
        if (current != null) {
            current.setCurrentBowlerName(newBowlerName);
            match = matchRepository.save(match);
            broadcastMatchUpdate(match);
        }
        return match;
    }

    @Transactional
    public CricketMatch changeStriker(Long matchId, String newStrikerName) {
        return changeBatter(matchId, "striker", newStrikerName);
    }

    @Transactional
    public CricketMatch changeBatter(Long matchId, String role, String newBatterName) {
        CricketMatch match = matchRepository.findById(matchId).orElseThrow();
        Innings current = (match.getStatus() == MatchStatus.SECOND_INNINGS) ? match.getSecondInnings() : match.getFirstInnings();
        if (current != null && !current.isCompleted()) {
            Team battingTeam = current.getBattingTeamName().equals(match.getTeamA().getName()) ? match.getTeamA() : match.getTeamB();
            Player player = findPlayer(battingTeam, newBatterName);
            if (player != null && !player.isOut()) {
                if ("nonStriker".equalsIgnoreCase(role)) {
                    current.setCurrentNonStrikerName(player.getName());
                } else {
                    current.setCurrentStrikerName(player.getName());
                }
            }
            sanitizeActiveBatters(current, battingTeam, match.getGullyRules());
            match = matchRepository.save(match);
            broadcastMatchUpdate(match);
        }
        return match;
    }

    @Transactional
    public CricketMatch swapActiveStrike(Long matchId) {
        CricketMatch match = matchRepository.findById(matchId).orElseThrow();
        Innings current = (match.getStatus() == MatchStatus.SECOND_INNINGS) ? match.getSecondInnings() : match.getFirstInnings();
        if (current != null) {
            swapStrike(current);
            match = matchRepository.save(match);
            broadcastMatchUpdate(match);
        }
        return match;
    }

    public List<CricketMatch> getAllMatches() {
        List<CricketMatch> list = matchRepository.findAllByOrderByCreatedAtDesc();
        boolean changed = false;
        for (CricketMatch match : list) {
            Innings current = (match.getStatus() == MatchStatus.SECOND_INNINGS) ? match.getSecondInnings() : match.getFirstInnings();
            if (current != null && !current.isCompleted()) {
                Team battingTeam = current.getBattingTeamName().equals(match.getTeamA().getName()) ? match.getTeamA() : match.getTeamB();
                sanitizeActiveBatters(current, battingTeam, match.getGullyRules());
                changed = true;
            }
        }
        if (changed) {
            list = matchRepository.saveAll(list);
        }
        return list;
    }

    public CricketMatch getMatchById(Long id) {
        CricketMatch match = matchRepository.findById(id).orElseThrow(() -> new RuntimeException("Match not found"));
        Innings current = (match.getStatus() == MatchStatus.SECOND_INNINGS) ? match.getSecondInnings() : match.getFirstInnings();
        if (current != null && !current.isCompleted()) {
            Team battingTeam = current.getBattingTeamName().equals(match.getTeamA().getName()) ? match.getTeamA() : match.getTeamB();
            sanitizeActiveBatters(current, battingTeam, match.getGullyRules());
            match = matchRepository.save(match);
        }
        return match;
    }

    @Transactional
    public void deleteMatch(Long id) {
        if (matchRepository.existsById(id)) {
            matchRepository.deleteById(id);
        }
    }

    @Transactional
    public void deleteAllMatches() {
        matchRepository.deleteAll();
    }

    public void sanitizeActiveBatters(Innings inn, Team battingTeam, GullyRules rules) {
        if (inn == null || battingTeam == null || battingTeam.getPlayers() == null || inn.isCompleted()) {
            return;
        }

        Player striker = findPlayer(battingTeam, inn.getCurrentStrikerName());
        Player nonStriker = findPlayer(battingTeam, inn.getCurrentNonStrikerName());

        boolean strikerIsOut = (striker != null && striker.isOut());
        boolean nonStrikerIsOut = (nonStriker != null && nonStriker.isOut());

        if (striker == null && inn.getCurrentStrikerName() != null && !inn.getCurrentStrikerName().isBlank()) {
            strikerIsOut = true;
        }
        if (nonStriker == null && inn.getCurrentNonStrikerName() != null && !inn.getCurrentNonStrikerName().isBlank()) {
            nonStrikerIsOut = true;
        }

        if (strikerIsOut) {
            String partner = (nonStriker != null && !nonStriker.isOut()) ? nonStriker.getName() : null;
            String nextBatter = findNextAvailableBatter(battingTeam, null, partner, striker != null ? striker.getName() : null);
            inn.setCurrentStrikerName(nextBatter);
            striker = findPlayer(battingTeam, nextBatter);
        }

        if (nonStrikerIsOut) {
            String partner = (striker != null && !striker.isOut()) ? striker.getName() : null;
            String nextBatter = findNextAvailableBatter(battingTeam, partner, null, nonStriker != null ? nonStriker.getName() : null);
            inn.setCurrentNonStrikerName(nextBatter);
            nonStriker = findPlayer(battingTeam, nextBatter);
        }

        boolean lastManStanding = (rules != null && rules.isLastManStanding());
        List<Player> available = battingTeam.getPlayers().stream()
                .filter(p -> !p.isOut())
                .toList();

        if (available.isEmpty()) {
            inn.setCurrentStrikerName(null);
            inn.setCurrentNonStrikerName(null);
            inn.setCompleted(true);
        } else if (available.size() == 1) {
            inn.setCurrentStrikerName(available.get(0).getName());
            inn.setCurrentNonStrikerName(null);
            if (!lastManStanding) {
                inn.setCompleted(true);
            }
        }
    }

    private String findNextAvailableBatter(Team battingTeam, String currentStrikerName, String currentNonStrikerName, String dismissedPlayerName) {
        if (battingTeam == null || battingTeam.getPlayers() == null) return null;
        for (Player p : battingTeam.getPlayers()) {
            if (p.isOut()) continue;
            String pName = p.getName() != null ? p.getName().trim() : "";
            if (pName.isEmpty()) continue;
            if (dismissedPlayerName != null && pName.equalsIgnoreCase(dismissedPlayerName.trim())) continue;
            if (currentStrikerName != null && pName.equalsIgnoreCase(currentStrikerName.trim())) continue;
            if (currentNonStrikerName != null && pName.equalsIgnoreCase(currentNonStrikerName.trim())) continue;
            return p.getName();
        }
        return null;
    }

    private void swapStrike(Innings inn) {
        String temp = inn.getCurrentStrikerName();
        inn.setCurrentStrikerName(inn.getCurrentNonStrikerName());
        inn.setCurrentNonStrikerName(temp);
    }

    private Player findPlayer(Team team, String name) {
        if (team == null || name == null) return null;
        String trimmed = name.trim();
        return team.getPlayers().stream()
                .filter(p -> p.getName() != null && p.getName().trim().equalsIgnoreCase(trimmed))
                .findFirst()
                .orElse(null);
    }

    private String buildDismissalString(WicketType type, String bowler, String fielder) {
        if (type == null) return "out";
        switch (type) {
            case BOWLED: return "b " + bowler;
            case CAUGHT: return "c " + (fielder != null ? fielder : "sub") + " b " + bowler;
            case ONE_TIP_ONE_HAND: return "c " + (fielder != null ? fielder : "sub") + " b " + bowler + " (1-Tip 1-Hand)";
            case RUN_OUT: return "run out (" + (fielder != null ? fielder : "direct hit") + ")";
            case STUMPED: return "st keeper b " + bowler;
            case HIT_WICKET: return "hit wicket b " + bowler;
            case ROOFTOP_LOST_BALL: return "hit to rooftop (Penalty Out)";
            case RETIRED_HURT: return "retired hurt";
            case LBW: return "lbw b " + bowler;
            default: return "out b " + bowler;
        }
    }

    private void broadcastMatchUpdate(CricketMatch match) {
        try {
            if (messagingTemplate != null) {
                messagingTemplate.convertAndSend("/topic/match/" + match.getId(), match);
                messagingTemplate.convertAndSend("/topic/matches", match);
            }
        } catch (Exception e) {
            // Ignore if websocket client not connected
        }
    }
}
