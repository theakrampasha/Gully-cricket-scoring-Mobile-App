import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gully_cricket_app/models/match_models.dart';
import 'package:gully_cricket_app/services/cricket_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CricketService.enableBackendSync = false;
  });

  group('Gully Cricket Complete Match Flow Test Suite', () {
    test('1. Create match, verify teams, toss and innings 1 initialization', () async {
      final service = CricketService();
      final match = await service.createMatch(
        teamAName: 'Mohalla Strikers',
        teamBName: 'Galli Blasters',
        teamAPlayers: ['Chintu (C)', 'Bunty', 'Bittu'],
        teamBPlayers: ['Sharma Ji (C)', 'Guddu', 'Pappu'],
        totalOvers: 2,
        tossWinner: 'Mohalla Strikers',
        tossDecision: 'BAT',
        gullyRules: GullyRulesModel(
          oneTipOneHandAllowed: true,
          lastManStanding: true,
          rooftopDirectOut: true,
          disableLbw: true,
        ),
      );

      expect(match.title, 'Mohalla Strikers vs Galli Blasters');
      expect(match.totalOvers, 2);
      expect(match.status, 'FIRST_INNINGS');
      expect(match.firstInnings, isNotNull);
      expect(match.firstInnings!.battingTeamName, 'Mohalla Strikers');
      expect(match.firstInnings!.currentStrikerName, 'Chintu (C)');
      expect(match.firstInnings!.currentNonStrikerName, 'Bunty');
      expect(match.firstInnings!.currentBowlerName, 'Sharma Ji (C)');
      expect(match.gullyRules.oneTipOneHandAllowed, isTrue);
    });

    test('2. Score runs, boundaries, strike rotation, and extras', () async {
      final service = CricketService();
      var match = await service.createMatch(
        teamAName: 'Mohalla Strikers',
        teamBName: 'Galli Blasters',
        teamAPlayers: ['Chintu', 'Bunty', 'Bittu'],
        teamBPlayers: ['Sharma Ji', 'Guddu', 'Pappu'],
        totalOvers: 2,
        tossWinner: 'Mohalla Strikers',
        tossDecision: 'BAT',
        gullyRules: GullyRulesModel(),
      );

      // Ball 1: 1 Single run -> strike rotates from Chintu to Bunty
      match = await service.recordBall(match, runsBatter: 1);
      expect(match.firstInnings!.totalRuns, 1);
      expect(match.firstInnings!.legalBallsBowled, 1);
      expect(match.firstInnings!.currentStrikerName, 'Bunty');
      expect(match.firstInnings!.currentNonStrikerName, 'Chintu');

      // Ball 2: 4 Boundary (Four) -> strike remains on Bunty
      match = await service.recordBall(match, runsBatter: 4);
      expect(match.firstInnings!.totalRuns, 5);
      expect(match.firstInnings!.legalBallsBowled, 2);
      expect(match.firstInnings!.currentStrikerName, 'Bunty');

      // Ball 3: 6 Maximum (Six) -> strike remains on Bunty
      match = await service.recordBall(match, runsBatter: 6);
      expect(match.firstInnings!.totalRuns, 11);
      expect(match.firstInnings!.legalBallsBowled, 3);

      // Ball 4: Wide ball (+1 run, not a legal delivery)
      match = await service.recordBall(match, extraRuns: 1, extraType: 'WIDE');
      expect(match.firstInnings!.totalRuns, 12);
      expect(match.firstInnings!.wideBalls, 1);
      expect(match.firstInnings!.legalBallsBowled, 3); // Does not increment legal balls

      // Ball 5: 2 runs
      match = await service.recordBall(match, runsBatter: 2);
      expect(match.firstInnings!.totalRuns, 14);
      expect(match.firstInnings!.legalBallsBowled, 4);

      // Ball 6: Dot ball (0 runs)
      match = await service.recordBall(match, runsBatter: 0);
      expect(match.firstInnings!.totalRuns, 14);
      expect(match.firstInnings!.legalBallsBowled, 5);

      // Ball 7: 1 run to complete over 1 (6 legal balls bowled)
      match = await service.recordBall(match, runsBatter: 1);
      expect(match.firstInnings!.totalRuns, 15);
      expect(match.firstInnings!.legalBallsBowled, 6);
      expect(match.firstInnings!.oversFormatted, '1.0');
    });

    test('3. Test One-Tip One-Hand and Clean Bowled wickets with bench entry', () async {
      final service = CricketService();
      var match = await service.createMatch(
        teamAName: 'Mohalla Strikers',
        teamBName: 'Galli Blasters',
        teamAPlayers: ['Chintu', 'Bunty', 'Bittu'],
        teamBPlayers: ['Sharma Ji', 'Guddu', 'Pappu'],
        totalOvers: 1,
        tossWinner: 'Mohalla Strikers',
        tossDecision: 'BAT',
        gullyRules: GullyRulesModel(oneTipOneHandAllowed: true),
      );

      // Striker Chintu gets out via iconic 1T1H
      match = await service.recordBall(
        match,
        runsBatter: 0,
        isWicket: true,
        wicketType: 'ONE_TIP_ONE_HAND',
        outPlayerName: 'Chintu',
        nextBatterName: 'Bittu',
      );

      expect(match.firstInnings!.wickets, 1);
      expect(match.firstInnings!.currentStrikerName, 'Bittu');
      final chintu = match.teamA.players.firstWhere((p) => p.name == 'Chintu');
      expect(chintu.isOut, isTrue);
      expect(chintu.dismissalInfo, contains('1-Tip 1-Hand'));
    });

    test('4. Test Undo functionality reverts stats accurately', () async {
      final service = CricketService();
      var match = await service.createMatch(
        teamAName: 'Mohalla Strikers',
        teamBName: 'Galli Blasters',
        teamAPlayers: ['Chintu', 'Bunty'],
        teamBPlayers: ['Sharma Ji', 'Guddu'],
        totalOvers: 1,
        tossWinner: 'Mohalla Strikers',
        tossDecision: 'BAT',
        gullyRules: GullyRulesModel(),
      );

      // Score a 6
      match = await service.recordBall(match, runsBatter: 6);
      expect(match.firstInnings!.totalRuns, 6);
      expect(match.firstInnings!.ballEvents.length, 1);

      // Undo the ball
      match = await service.undoBall(match);
      expect(match.firstInnings!.totalRuns, 0);
      expect(match.firstInnings!.legalBallsBowled, 0);
      expect(match.firstInnings!.ballEvents.length, 0);
    });

    test('5. Complete Match Chase: 1st Innings -> Break -> 2nd Innings Target Chase -> Victory', () async {
      final service = CricketService();
      // 1 Over match for swift verification
      var match = await service.createMatch(
        teamAName: 'Team Alpha',
        teamBName: 'Team Beta',
        teamAPlayers: ['Player A1', 'Player A2'],
        teamBPlayers: ['Player B1', 'Player B2'],
        totalOvers: 1,
        tossWinner: 'Team Alpha',
        tossDecision: 'BAT',
        gullyRules: GullyRulesModel(),
      );

      // Bowl 6 balls in Innings 1 (all 2s = 12 runs total)
      for (int i = 0; i < 6; i++) {
        match = await service.recordBall(match, runsBatter: 2);
      }

      // Check Innings 1 finished and transitioned to Innings Break
      expect(match.firstInnings!.totalRuns, 12);
      expect(match.firstInnings!.isCompleted, isTrue);
      expect(match.isInningsBreak, isTrue);

      // Start 2nd Innings
      match = await service.startSecondInnings(match);
      expect(match.status, 'SECOND_INNINGS');
      expect(match.secondInnings, isNotNull);
      expect(match.secondInnings!.targetRuns, 13); // Target is 12 + 1 = 13
      expect(match.secondInnings!.battingTeamName, 'Team Beta');

      // Team Beta chases target: hits two 6s and a 2 (14 runs total -> Target Achieved!)
      match = await service.recordBall(match, runsBatter: 6);
      match = await service.recordBall(match, runsBatter: 6);
      match = await service.recordBall(match, runsBatter: 2);

      // Verify Match Finished & Winner
      expect(match.isFinished, isTrue);
      expect(match.status, 'COMPLETED');
      expect(match.winnerTeamName, 'Team Beta');
      expect(match.resultMessage, contains('Team Beta won by'));
      expect(match.playerOfTheMatch, isNotNull);
    });
  });
}
