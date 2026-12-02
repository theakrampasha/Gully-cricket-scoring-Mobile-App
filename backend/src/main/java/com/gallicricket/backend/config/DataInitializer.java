package com.gallicricket.backend.config;

import com.gallicricket.backend.dto.CreateMatchRequest;
import com.gallicricket.backend.dto.RecordBallRequest;
import com.gallicricket.backend.model.CricketMatch;
import com.gallicricket.backend.model.ExtraType;
import com.gallicricket.backend.model.GullyRules;
import com.gallicricket.backend.model.WicketType;
import com.gallicricket.backend.repository.CricketMatchRepository;
import com.gallicricket.backend.service.CricketScoringService;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.List;

@Configuration
public class DataInitializer {

    @Bean
    CommandLineRunner initData(CricketMatchRepository matchRepository, CricketScoringService scoringService) {
        return args -> {
            if (matchRepository.count() == 0) {
                CreateMatchRequest req = new CreateMatchRequest();
                req.setTitle("Mohalla Premier League - Match 01");
                req.setVenue("Sharma Ji Ki Galli");
                req.setTotalOvers(5);
                req.setPlayersPerTeam(5);

                req.setTeamAName("Street Strikers");
                req.setTeamAShortCode("STR");
                req.setTeamAColor("#10B981");
                req.setTeamAPlayers(List.of("Chintu (C)", "Bunty", "Bittu", "Rocky", "Sonu"));

                req.setTeamBName("Galli Blasters");
                req.setTeamBShortCode("BLA");
                req.setTeamBColor("#F59E0B");
                req.setTeamBPlayers(List.of("Sharma Ji (C)", "Guddu", "Pappu", "Cheeku", "Monu"));

                req.setTossWinner("TEAM_A");
                req.setTossDecision("BAT");

                GullyRules rules = new GullyRules();
                rules.setOneTipOneHandAllowed(true);
                rules.setLastManStanding(true);
                rules.setRooftopDirectOut(true);
                rules.setDisableLbw(true);
                req.setGullyRules(rules);

                CricketMatch match = scoringService.createMatch(req);

                // Play a few balls to give life to the sample match!
                // Ball 1: 1 run
                RecordBallRequest b1 = new RecordBallRequest();
                b1.setRunsBatter(1);
                b1.setShotZone("COVER_DRIVE");
                scoringService.recordBall(match.getId(), b1);

                // Ball 2: 4 runs (Cracking boundary!)
                RecordBallRequest b2 = new RecordBallRequest();
                b2.setRunsBatter(4);
                b2.setShotZone("PULL_SHOT");
                scoringService.recordBall(match.getId(), b2);

                // Ball 3: Dot ball
                RecordBallRequest b3 = new RecordBallRequest();
                b3.setRunsBatter(0);
                b3.setShotZone("STRAIGHT_DRIVE");
                scoringService.recordBall(match.getId(), b3);

                // Ball 4: SIXER out of the gully!
                RecordBallRequest b4 = new RecordBallRequest();
                b4.setRunsBatter(6);
                b4.setShotZone("MID_WICKET");
                scoringService.recordBall(match.getId(), b4);

                // Ball 5: WICKET - Classic One-Tip One-Hand!
                RecordBallRequest b5 = new RecordBallRequest();
                b5.setWicket(true);
                b5.setWicketType(WicketType.ONE_TIP_ONE_HAND);
                b5.setFielderName("Guddu");
                b5.setNextBatterName("Bittu");
                scoringService.recordBall(match.getId(), b5);

                // Ball 6: 2 runs
                RecordBallRequest b6 = new RecordBallRequest();
                b6.setRunsBatter(2);
                b6.setShotZone("LONG_ON");
                b6.setNextBowlerName("Pappu");
                scoringService.recordBall(match.getId(), b6);
            }
        };
    }
}
