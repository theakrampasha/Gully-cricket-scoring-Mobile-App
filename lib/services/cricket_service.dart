import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/match_models.dart';
import 'database_helper.dart';

class CricketService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  static bool enableBackendSync = true;

  // Base URLs: 10.0.2.2 for Android emulator, localhost for Windows/Web, configurable LAN IP
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8085/api/matches';
    }
    // Android emulator loops back to host PC
    return 'http://10.0.2.2:8085/api/matches';
  }

  static const String lanBaseUrl = 'http://192.168.1.9:8085/api/matches';

  Future<MatchModel?> getActiveMatch() async {
    // 1. Fetch from local SQLite storage first for instant offline startup
    MatchModel? localMatch = await _dbHelper.getActiveMatch();

    // 2. Try background sync from Spring Boot backend if available
    if (enableBackendSync) {
      try {
        final response = await http
            .get(Uri.parse(baseUrl))
            .timeout(const Duration(milliseconds: 1500));
        if (response.statusCode == 200) {
          final List list = jsonDecode(response.body);
          if (list.isNotEmpty) {
            final serverMatch = MatchModel.fromJson(list.first);
            await _dbHelper.saveMatch(serverMatch);
            return serverMatch;
          }
        }
      } catch (e) {
        debugPrint('Backend sync offline, serving local match: $e');
      }
    }

    return localMatch;
  }

  Future<MatchModel> createMatch({
    required String teamAName,
    required String teamBName,
    required List<String> teamAPlayers,
    required List<String> teamBPlayers,
    required int totalOvers,
    required String tossWinner,
    required String tossDecision,
    required GullyRulesModel gullyRules,
  }) async {
    final Map<String, dynamic> payload = {
      'teamAName': teamAName,
      'teamBName': teamBName,
      'teamAPlayers': teamAPlayers,
      'teamBPlayers': teamBPlayers,
      'totalOvers': totalOvers,
      'tossWinner': tossWinner,
      'tossDecision': tossDecision,
      'gullyRules': gullyRules.toJson(),
    };

    // 1. Try sending to Spring Boot backend
    if (enableBackendSync) {
      try {
        final response = await http
            .post(
              Uri.parse(baseUrl),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            )
            .timeout(const Duration(seconds: 2));

        if (response.statusCode == 200 || response.statusCode == 201) {
          final match = MatchModel.fromJson(jsonDecode(response.body));
          await _dbHelper.saveMatch(match);
          return match;
        }
      } catch (e) {
        debugPrint('Backend createMatch offline, creating match locally: $e');
      }
    }

    // 2. Offline Fallback: Create and persist completely in SQLite
    final localMatch = _createLocalMatch(
      teamAName: teamAName,
      teamBName: teamBName,
      teamAPlayers: teamAPlayers,
      teamBPlayers: teamBPlayers,
      totalOvers: totalOvers,
      tossWinner: tossWinner,
      tossDecision: tossDecision,
      gullyRules: gullyRules,
    );

    await _dbHelper.saveMatch(localMatch);
    return localMatch;
  }

  MatchModel _createLocalMatch({
    required String teamAName,
    required String teamBName,
    required List<String> teamAPlayers,
    required List<String> teamBPlayers,
    required int totalOvers,
    required String tossWinner,
    required String tossDecision,
    required GullyRulesModel gullyRules,
  }) {
    final teamA = TeamModel(
      id: 1,
      name: teamAName,
      shortCode: teamAName.length >= 3 ? teamAName.substring(0, 3).toUpperCase() : teamAName.toUpperCase(),
      themeColor: '#F97316',
      players: teamAPlayers.asMap().entries.map((e) {
        return PlayerModel(
          id: e.key + 1,
          name: e.value,
          isCaptain: e.key == 0,
        );
      }).toList(),
    );

    final teamB = TeamModel(
      id: 2,
      name: teamBName,
      shortCode: teamBName.length >= 3 ? teamBName.substring(0, 3).toUpperCase() : teamBName.toUpperCase(),
      themeColor: '#2563EB',
      players: teamBPlayers.asMap().entries.map((e) {
        return PlayerModel(
          id: e.key + 10,
          name: e.value,
          isCaptain: e.key == 0,
        );
      }).toList(),
    );

    final bool isTeamABattingFirst =
        (tossWinner == teamAName && tossDecision.toUpperCase() == 'BAT') ||
        (tossWinner == teamBName && tossDecision.toUpperCase() == 'BOWL');

    final battingFirstTeam = isTeamABattingFirst ? teamA : teamB;
    final bowlingFirstTeam = isTeamABattingFirst ? teamB : teamA;

    final firstInnings = InningsModel(
      id: 1,
      inningsNumber: 1,
      battingTeamName: battingFirstTeam.name,
      bowlingTeamName: bowlingFirstTeam.name,
      currentStrikerName: battingFirstTeam.players.isNotEmpty
          ? battingFirstTeam.players[0].name
          : 'Player 1',
      currentNonStrikerName: battingFirstTeam.players.length > 1
          ? battingFirstTeam.players[1].name
          : (battingFirstTeam.players.isNotEmpty ? battingFirstTeam.players[0].name : 'Player 2'),
      currentBowlerName: bowlingFirstTeam.players.isNotEmpty
          ? bowlingFirstTeam.players[0].name
          : 'Bowler 1',
      ballEvents: [],
    );

    return MatchModel(
      id: DateTime.now().millisecondsSinceEpoch % 100000,
      title: '$teamAName vs $teamBName',
      venue: 'Main Street Turf',
      totalOvers: totalOvers,
      playersPerTeam: teamAPlayers.length,
      tossWinner: tossWinner,
      tossDecision: tossDecision,
      status: 'FIRST_INNINGS',
      gullyRules: gullyRules,
      teamA: teamA,
      teamB: teamB,
      firstInnings: firstInnings,
    );
  }

  Future<MatchModel> recordBall(
    MatchModel currentMatch, {
    int runsBatter = 0,
    int extraRuns = 0,
    String extraType = 'NONE',
    bool isWicket = false,
    String? wicketType,
    String? outPlayerName,
    String? nextBatterName,
    String? shotZone,
  }) async {
    final payload = {
      'runsBatter': runsBatter,
      'extraRuns': extraRuns,
      'extraType': extraType,
      'isWicket': isWicket,
      'wicket': isWicket,
      'wicketType': wicketType,
      'outPlayerName': outPlayerName,
      'nextBatterName': nextBatterName,
      'shotZone': shotZone,
    };

    // Try backend sync
    if (enableBackendSync) {
      try {
        final response = await http
            .post(
              Uri.parse('$baseUrl/${currentMatch.id}/ball'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            )
            .timeout(const Duration(seconds: 2));

        if (response.statusCode == 200) {
          final updated = MatchModel.fromJson(jsonDecode(response.body));
          await _dbHelper.saveMatch(updated);
          return updated;
        }
      } catch (e) {
        debugPrint('Backend recordBall offline, calculating locally: $e');
      }
    }

    // Offline local scoring calculation
    final updated = _applyLocalBall(currentMatch, payload);
    await _dbHelper.saveMatch(updated);
    return updated;
  }

  MatchModel _applyLocalBall(MatchModel match, Map<String, dynamic> req) {
    final isSecondInnings = match.status == 'SECOND_INNINGS';
    final inn = isSecondInnings ? match.secondInnings : match.firstInnings;
    if (inn == null || match.isFinished) return match;

    final extraType = req['extraType'] as String? ?? 'NONE';
    final isLegal = extraType != 'WIDE' && extraType != 'NO_BALL';
    final runsBatter = req['runsBatter'] as int? ?? 0;
    final extraRuns = req['extraRuns'] as int? ?? 0;
    final totalBallRuns = runsBatter + extraRuns;
    final isWicket = req['isWicket'] == true || req['wicket'] == true;
    final wicketType = req['wicketType'] as String?;

    final battingTeam = match.battingTeam;
    final bowlingTeam = match.bowlingTeam;

    // 1. Update Striker Stats
    final striker = battingTeam.players.firstWhere(
      (p) => p.name.trim().toLowerCase() == inn.currentStrikerName.trim().toLowerCase(),
      orElse: () => battingTeam.players.isNotEmpty ? battingTeam.players.first : PlayerModel(id: 0, name: inn.currentStrikerName),
    );

    if (isLegal || extraType == 'NO_BALL') {
      striker.ballsFaced += 1;
    }
    if (extraType == 'NONE' || extraType == 'NO_BALL') {
      striker.runsScored += runsBatter;
      if (runsBatter == 4) striker.fours += 1;
      if (runsBatter >= 6) striker.sixes += 1;
    }

    // 2. Update Bowler Stats
    final bowler = bowlingTeam.players.firstWhere(
      (p) => p.name.trim().toLowerCase() == inn.currentBowlerName.trim().toLowerCase(),
      orElse: () => bowlingTeam.players.isNotEmpty ? bowlingTeam.players.first : PlayerModel(id: 0, name: inn.currentBowlerName),
    );

    if (isLegal) bowler.ballsBowled += 1;
    int runsConcededOnBall = runsBatter;
    if (extraType == 'WIDE' || extraType == 'NO_BALL') {
      runsConcededOnBall += extraRuns;
    }
    bowler.runsConceded += runsConcededOnBall;
    if (isWicket && wicketType != 'RUN_OUT' && wicketType != 'RETIRED_HURT') {
      bowler.wicketsTaken += 1;
    }

    // 3. Update Innings Score
    inn.totalRuns += totalBallRuns;
    if (extraType == 'WIDE') inn.wideBalls += 1;
    if (extraType == 'NO_BALL') inn.noBalls += 1;
    if (extraType == 'BYE') inn.byes += extraRuns;
    if (extraType == 'LEG_BYE') inn.legByes += extraRuns;

    int currentBallInOver = isLegal ? (inn.legalBallsBowled % 6) + 1 : (inn.legalBallsBowled % 6);
    int currentOverNumber = inn.legalBallsBowled ~/ 6;

    if (isLegal) {
      inn.legalBallsBowled += 1;
    }

    // 4. Create and append BallEvent
    final ballEvent = BallEventModel(
      matchId: match.id,
      ballNumberInMatch: inn.ballEvents.length + 1,
      overNumber: currentOverNumber,
      ballInOver: currentBallInOver,
      isLegalDelivery: isLegal,
      runsBatter: runsBatter,
      extraRuns: extraRuns,
      extraType: extraType,
      totalRuns: totalBallRuns,
      isWicket: isWicket,
      wicketType: wicketType,
      strikerName: inn.currentStrikerName,
      nonStrikerName: inn.currentNonStrikerName,
      bowlerName: inn.currentBowlerName,
      outPlayerName: req['outPlayerName'],
      shotZone: req['shotZone'],
      commentary: _generateCommentary(runsBatter, extraType, isWicket, wicketType),
    );
    inn.ballEvents.add(ballEvent);

    // 5. Handle Wicket Dismissal & Bench Rotation
    if (isWicket) {
      inn.wickets += 1;
      final outPlayerName = req['outPlayerName'] as String?;
      final isNonStrikerOut = outPlayerName != null &&
          outPlayerName.trim().toLowerCase() == inn.currentNonStrikerName.trim().toLowerCase();

      final dismissedBatter = isNonStrikerOut
          ? battingTeam.players.firstWhere(
              (p) => p.name.trim().toLowerCase() == inn.currentNonStrikerName.trim().toLowerCase(),
              orElse: () => striker,
            )
          : striker;

      dismissedBatter.isOut = true;
      dismissedBatter.dismissalInfo = wicketType == 'ONE_TIP_ONE_HAND'
          ? 'c (1-Tip 1-Hand) b ${bowler.name}'
          : wicketType == 'BOWLED'
              ? 'b ${bowler.name}'
              : '$wicketType b ${bowler.name}';

      // Pick incoming batter from bench
      String? incoming = req['nextBatterName'] as String?;
      if (incoming == null || incoming.isEmpty) {
        for (var p in battingTeam.players) {
          if (!p.isOut &&
              p.name != inn.currentStrikerName &&
              p.name != inn.currentNonStrikerName) {
            incoming = p.name;
            break;
          }
        }
      }

      if (incoming != null) {
        if (isNonStrikerOut) {
          inn.currentNonStrikerName = incoming;
        } else {
          inn.currentStrikerName = incoming;
        }
      }
    }

    // 6. Strike Rotation on Odd Runs
    if (runsBatter % 2 != 0 || (extraType == 'BYE' && extraRuns % 2 != 0)) {
      final temp = inn.currentStrikerName;
      inn.currentStrikerName = inn.currentNonStrikerName;
      inn.currentNonStrikerName = temp;
    }

    // 7. End of Over Rotation (every 6 legal balls)
    final bool overEnded = isLegal && (inn.legalBallsBowled % 6 == 0);
    if (overEnded) {
      final temp = inn.currentStrikerName;
      inn.currentStrikerName = inn.currentNonStrikerName;
      inn.currentNonStrikerName = temp;

      // Automatically advance bowler if available
      final currentBowlerIndex = bowlingTeam.players.indexWhere(
        (p) => p.name.trim().toLowerCase() == inn.currentBowlerName.trim().toLowerCase(),
      );
      if (currentBowlerIndex != -1 && bowlingTeam.players.length > 1) {
        final nextIndex = (currentBowlerIndex + 1) % bowlingTeam.players.length;
        inn.currentBowlerName = bowlingTeam.players[nextIndex].name;
      }
    }

    // 8. Innings & Match Progress Transitions
    final maxBalls = match.totalOvers * 6;
    final totalBatters = battingTeam.players.isNotEmpty ? battingTeam.players.length : match.playersPerTeam;
    final maxWickets = match.gullyRules.lastManStanding ? totalBatters : (totalBatters > 1 ? totalBatters - 1 : 1);

    final bool inningsDone = (inn.legalBallsBowled >= maxBalls) || (inn.wickets >= maxWickets);

    if (!isSecondInnings) {
      if (inningsDone) {
        inn.isCompleted = true;
        match.status = 'INNINGS_BREAK';
      }
    } else {
      final target = inn.targetRuns ?? ((match.firstInnings?.totalRuns ?? 0) + 1);

      if (inn.totalRuns >= target) {
        inn.isCompleted = true;
        match.status = 'COMPLETED';
        match.winnerTeamName = inn.battingTeamName;
        final wicketsLeft = maxWickets - inn.wickets;
        match.resultMessage = '${inn.battingTeamName} won by $wicketsLeft wicket${wicketsLeft == 1 ? '' : 's'}!';
        match.winMargin = '$wicketsLeft wickets';
        _decidePlayerOfTheMatch(match);
      } else if (inningsDone) {
        inn.isCompleted = true;
        match.status = 'COMPLETED';
        if (inn.totalRuns == target - 1) {
          match.status = 'TIED';
          match.winnerTeamName = 'Match Tied';
          match.resultMessage = 'Match TIED! What a street thriller!';
          match.winMargin = 'Scores level';
        } else {
          final runDiff = (target - 1) - inn.totalRuns;
          match.winnerTeamName = inn.bowlingTeamName;
          match.resultMessage = '${inn.bowlingTeamName} won by $runDiff run${runDiff == 1 ? '' : 's'}!';
          match.winMargin = '$runDiff runs';
        }
        _decidePlayerOfTheMatch(match);
      }
    }

    _sanitizeActiveBatters(inn, battingTeam);
    return match;
  }

  void _sanitizeActiveBatters(InningsModel inn, TeamModel battingTeam) {
    if (inn.isCompleted) return;
    bool isOut(String name) {
      final p = battingTeam.players.firstWhere(
        (pl) => pl.name.trim().toLowerCase() == name.trim().toLowerCase(),
        orElse: () => PlayerModel(id: -1, name: '', isOut: true),
      );
      return p.isOut;
    }

    final available = battingTeam.players.where((p) => !p.isOut).toList();

    if (isOut(inn.currentStrikerName) && available.isNotEmpty) {
      final next = available.firstWhere(
        (p) => p.name != inn.currentNonStrikerName,
        orElse: () => available.first,
      );
      inn.currentStrikerName = next.name;
    }

    if (isOut(inn.currentNonStrikerName) && available.length > 1) {
      final next = available.firstWhere(
        (p) => p.name != inn.currentStrikerName,
        orElse: () => available.last,
      );
      inn.currentNonStrikerName = next.name;
    }
  }

  void _decidePlayerOfTheMatch(MatchModel match) {
    List<PlayerModel> allPlayers = [];
    allPlayers.addAll(match.teamA.players);
    allPlayers.addAll(match.teamB.players);

    PlayerModel? bestPlayer;
    double maxPts = -1;

    for (var p in allPlayers) {
      if (p.mvpPoints > maxPts) {
        maxPts = p.mvpPoints;
        bestPlayer = p;
      }
    }

    if (bestPlayer != null) {
      match.playerOfTheMatch = bestPlayer.name;
    }
  }

  String _generateCommentary(int runs, String extraType, bool isWicket, String? wicketType) {
    if (isWicket) {
      if (wicketType == 'ONE_TIP_ONE_HAND') return '🧤 Caught 1-Tip 1-Hand! Authentic street brilliance!';
      if (wicketType == 'ROOFTOP_LOST_BALL') return '🏠 Direct hit over the rooftop! Ball lost, batter OUT!';
      if (wicketType == 'BOWLED') return '🎯 Clean bowled! Stumps knocked flat!';
      return '💥 OUT! Big wicket down!';
    }
    if (extraType == 'WIDE') return 'Wide delivery! Extra run gifted to batting side.';
    if (extraType == 'NO_BALL') return 'No Ball! Overstepping the chalk line!';
    if (runs >= 6) return '🚀 Smashed out of the gully for a massive SIX!';
    if (runs == 4) return '⚡ Pierces between parked scooters for a cracking FOUR!';
    if (runs == 0) return 'Solid block, no run taken.';
    return '$runs run${runs > 1 ? "s" : ""} worked into the gap.';
  }

  Future<MatchModel> swapStrike(MatchModel currentMatch) async {
    // Try backend
    if (enableBackendSync) {
      try {
        final response = await http
            .post(Uri.parse('$baseUrl/${currentMatch.id}/swap-strike'))
            .timeout(const Duration(seconds: 1));
        if (response.statusCode == 200) {
          final updated = MatchModel.fromJson(jsonDecode(response.body));
          await _dbHelper.saveMatch(updated);
          return updated;
        }
      } catch (_) {}
    }

    final inn = currentMatch.activeInnings;
    if (inn != null) {
      final tmp = inn.currentStrikerName;
      inn.currentStrikerName = inn.currentNonStrikerName;
      inn.currentNonStrikerName = tmp;
      await _dbHelper.saveMatch(currentMatch);
    }
    return currentMatch;
  }

  Future<MatchModel> changeBowler(MatchModel currentMatch, String bowlerName) async {
    if (enableBackendSync) {
      try {
        final response = await http
            .post(
              Uri.parse('$baseUrl/${currentMatch.id}/bowler'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'bowlerName': bowlerName}),
            )
            .timeout(const Duration(seconds: 1));
        if (response.statusCode == 200) {
          final updated = MatchModel.fromJson(jsonDecode(response.body));
          await _dbHelper.saveMatch(updated);
          return updated;
        }
      } catch (_) {}
    }

    final inn = currentMatch.activeInnings;
    if (inn != null) {
      inn.currentBowlerName = bowlerName;
      await _dbHelper.saveMatch(currentMatch);
    }
    return currentMatch;
  }

  Future<MatchModel> changeBatter(MatchModel currentMatch, {required bool isStriker, required String batterName}) async {
    if (enableBackendSync) {
      try {
        final endpoint = isStriker ? 'striker' : 'batter';
        final response = await http
            .post(
              Uri.parse('$baseUrl/${currentMatch.id}/$endpoint'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({isStriker ? 'strikerName' : 'batterName': batterName}),
            )
            .timeout(const Duration(seconds: 1));
        if (response.statusCode == 200) {
          final updated = MatchModel.fromJson(jsonDecode(response.body));
          await _dbHelper.saveMatch(updated);
          return updated;
        }
      } catch (_) {}
    }

    final inn = currentMatch.activeInnings;
    if (inn != null) {
      if (isStriker) {
        inn.currentStrikerName = batterName;
      } else {
        inn.currentNonStrikerName = batterName;
      }
      await _dbHelper.saveMatch(currentMatch);
    }
    return currentMatch;
  }

  Future<MatchModel> undoBall(MatchModel currentMatch) async {
    // Try backend
    if (enableBackendSync) {
      try {
        final response = await http
            .post(Uri.parse('$baseUrl/${currentMatch.id}/undo'))
            .timeout(const Duration(seconds: 2));
        if (response.statusCode == 200) {
          final updated = MatchModel.fromJson(jsonDecode(response.body));
          await _dbHelper.saveMatch(updated);
          return updated;
        }
      } catch (_) {}
    }

    // Offline undo: Rebuild match state by removing last ball event
    final inn = currentMatch.activeInnings;
    if (inn == null || inn.ballEvents.isEmpty) return currentMatch;

    inn.ballEvents.removeLast();
    _rebuildInningsFromEvents(currentMatch);
    await _dbHelper.saveMatch(currentMatch);
    return currentMatch;
  }

  void _rebuildInningsFromEvents(MatchModel match) {
    // Reset players
    for (var p in match.teamA.players) {
      _resetPlayer(p);
    }
    for (var p in match.teamB.players) {
      _resetPlayer(p);
    }

    if (match.firstInnings != null) {
      _replayInnings(match, match.firstInnings!);
    }
    if (match.secondInnings != null) {
      _replayInnings(match, match.secondInnings!);
    }

    if (match.isFinished) {
      match.status = match.secondInnings != null ? 'SECOND_INNINGS' : 'FIRST_INNINGS';
      match.winnerTeamName = null;
      match.resultMessage = null;
      match.winMargin = null;
      match.playerOfTheMatch = null;
    }
  }

  void _resetPlayer(PlayerModel p) {
    p.runsScored = 0;
    p.ballsFaced = 0;
    p.fours = 0;
    p.sixes = 0;
    p.isOut = false;
    p.dismissalInfo = null;
    p.ballsBowled = 0;
    p.runsConceded = 0;
    p.wicketsTaken = 0;
    p.maidens = 0;
  }

  void _replayInnings(MatchModel match, InningsModel inn) {
    final events = List<BallEventModel>.from(inn.ballEvents);
    inn.totalRuns = 0;
    inn.wickets = 0;
    inn.legalBallsBowled = 0;
    inn.wideBalls = 0;
    inn.noBalls = 0;
    inn.byes = 0;
    inn.legByes = 0;
    inn.ballEvents.clear();

    final battingTeam = inn.battingTeamName == match.teamA.name ? match.teamA : match.teamB;
    if (battingTeam.players.isNotEmpty) {
      inn.currentStrikerName = battingTeam.players[0].name;
      inn.currentNonStrikerName = battingTeam.players.length > 1 ? battingTeam.players[1].name : battingTeam.players[0].name;
    }

    for (var ev in events) {
      _applyLocalBall(match, {
        'runsBatter': ev.runsBatter,
        'extraRuns': ev.extraRuns,
        'extraType': ev.extraType,
        'isWicket': ev.isWicket,
        'wicketType': ev.wicketType,
        'outPlayerName': ev.outPlayerName,
        'shotZone': ev.shotZone,
      });
    }
  }

  Future<MatchModel> startSecondInnings(MatchModel currentMatch) async {
    if (enableBackendSync) {
      try {
        final response = await http
            .post(Uri.parse('$baseUrl/${currentMatch.id}/start-second-innings'))
            .timeout(const Duration(seconds: 2));
        if (response.statusCode == 200) {
          final updated = MatchModel.fromJson(jsonDecode(response.body));
          await _dbHelper.saveMatch(updated);
          return updated;
        }
      } catch (_) {}
    }

    // Offline second innings initialization
    final target = (currentMatch.firstInnings?.totalRuns ?? 0) + 1;
    final chaserTeam = currentMatch.firstInnings?.battingTeamName == currentMatch.teamA.name
        ? currentMatch.teamB
        : currentMatch.teamA;
    final defendingTeam = chaserTeam == currentMatch.teamA ? currentMatch.teamB : currentMatch.teamA;

    currentMatch.secondInnings = InningsModel(
      id: 2,
      inningsNumber: 2,
      battingTeamName: chaserTeam.name,
      bowlingTeamName: defendingTeam.name,
      targetRuns: target,
      currentStrikerName: chaserTeam.players.isNotEmpty ? chaserTeam.players[0].name : 'Player 1',
      currentNonStrikerName: chaserTeam.players.length > 1
          ? chaserTeam.players[1].name
          : (chaserTeam.players.isNotEmpty ? chaserTeam.players[0].name : 'Player 2'),
      currentBowlerName: defendingTeam.players.isNotEmpty ? defendingTeam.players[0].name : 'Bowler 1',
      ballEvents: [],
    );
    currentMatch.status = 'SECOND_INNINGS';

    await _dbHelper.saveMatch(currentMatch);
    return currentMatch;
  }

  Future<void> deleteMatch(int? id) async {
    try {
      if (id != null) {
        await http
            .delete(Uri.parse('$baseUrl/$id'))
            .timeout(const Duration(seconds: 1));
      }
    } catch (_) {}
    await _dbHelper.deleteMatch(id);
  }

  Future<void> clearAll() async {
    try {
      await http.delete(Uri.parse(baseUrl)).timeout(const Duration(seconds: 1));
    } catch (_) {}
    await _dbHelper.clearAll();
  }

  Future<MatchModel?> addPlayerToActiveMatch({
    required MatchModel match,
    required String teamName,
    required String playerName,
  }) async {
    final trimmed = playerName.trim();
    if (trimmed.isEmpty) return match;

    final isTeamA = match.teamA.name.trim().toLowerCase() == teamName.trim().toLowerCase();
    final targetTeam = isTeamA ? match.teamA : match.teamB;

    if (targetTeam.players.any((p) => p.name.trim().toLowerCase() == trimmed.toLowerCase())) {
      return match;
    }

    final newId = targetTeam.players.length + (isTeamA ? 1 : 20);
    targetTeam.players.add(PlayerModel(
      id: newId,
      name: trimmed,
      isCaptain: false,
    ));

    await _dbHelper.saveMatch(match);
    return match;
  }
}
