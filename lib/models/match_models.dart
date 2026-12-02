class CustomGullyRule {
  String id;
  String title;
  String description;
  bool isEnabled;
  bool isCustom;

  CustomGullyRule({
    required this.id,
    required this.title,
    this.description = '',
    this.isEnabled = true,
    this.isCustom = true,
  });

  factory CustomGullyRule.fromJson(Map<String, dynamic> json) {
    return CustomGullyRule(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title']?.toString() ?? 'Custom Rule',
      description: json['description']?.toString() ?? '',
      isEnabled: json['isEnabled'] ?? true,
      isCustom: json['isCustom'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'isEnabled': isEnabled,
    'isCustom': isCustom,
  };
}

class GullyRulesModel {
  bool oneTipOneHandAllowed;
  bool lastManStanding;
  bool rooftopDirectOut;
  bool disableLbw;
  int wideRuns;
  int noBallRuns;
  bool rebowlOnWide;
  bool rebowlOnNoBall;
  int maxOversPerBowler;
  List<CustomGullyRule> customRules;

  GullyRulesModel({
    this.oneTipOneHandAllowed = true,
    this.lastManStanding = true,
    this.rooftopDirectOut = true,
    this.disableLbw = true,
    this.wideRuns = 1,
    this.noBallRuns = 1,
    this.rebowlOnWide = true,
    this.rebowlOnNoBall = true,
    this.maxOversPerBowler = 2,
    List<CustomGullyRule>? customRules,
  }) : customRules = customRules ?? _defaultRules();

  static List<CustomGullyRule> _defaultRules() => [
    CustomGullyRule(
      id: 'one_tip_one_hand',
      title: '🧤 One-Tip One-Hand Out',
      description: 'Ball caught with single hand after one bounce is OUT',
      isEnabled: true,
      isCustom: false,
    ),
    CustomGullyRule(
      id: 'car_window_out',
      title: '🚗 Hit Car / Direct Window = Out',
      description: 'Batter OUT + retrieves ball + 5 runs penalty',
      isEnabled: true,
      isCustom: false,
    ),
    CustomGullyRule(
      id: 'wire_dead_ball',
      title: '⚡ Hit Electric Wire = Dead Ball',
      description: 'Delivery must be re-bowled with no runs scored',
      isEnabled: true,
      isCustom: false,
    ),
    CustomGullyRule(
      id: 'last_man_standing',
      title: '🏃 Last Man Standing',
      description: 'Last batter plays alone from both ends',
      isEnabled: true,
      isCustom: false,
    ),
    CustomGullyRule(
      id: 'no_lbw',
      title: '🚫 No LBW Rule',
      description: 'Leg Before Wicket is strictly disabled on the street',
      isEnabled: true,
      isCustom: false,
    ),
    CustomGullyRule(
      id: 'underarm_bowling',
      title: '🎾 Underarm Bowling Only',
      description: 'Overarm chucking is illegal; underarm only',
      isEnabled: false,
      isCustom: false,
    ),
  ];

  void addRule(String title, String desc) {
    customRules.add(CustomGullyRule(
      id: 'rule_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: desc,
      isEnabled: true,
      isCustom: true,
    ));
  }

  void deleteRule(String id) {
    customRules.removeWhere((r) => r.id == id);
  }

  void toggleRule(String id, bool val) {
    for (final r in customRules) {
      if (r.id == id) {
        r.isEnabled = val;
        break;
      }
    }
  }

  factory GullyRulesModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return GullyRulesModel();
    final rawRules = json['customRules'];
    List<CustomGullyRule>? parsedRules;
    if (rawRules is List) {
      parsedRules = rawRules
          .whereType<Map<String, dynamic>>()
          .map((m) => CustomGullyRule.fromJson(m))
          .toList();
    }

    return GullyRulesModel(
      oneTipOneHandAllowed: json['oneTipOneHandAllowed'] ?? true,
      lastManStanding: json['lastManStanding'] ?? true,
      rooftopDirectOut: json['rooftopDirectOut'] ?? true,
      disableLbw: json['disableLbw'] ?? true,
      wideRuns: json['wideRuns'] ?? 1,
      noBallRuns: json['noBallRuns'] ?? 1,
      rebowlOnWide: json['rebowlOnWide'] ?? true,
      rebowlOnNoBall: json['rebowlOnNoBall'] ?? true,
      maxOversPerBowler: json['maxOversPerBowler'] ?? 2,
      customRules: parsedRules,
    );
  }

  Map<String, dynamic> toJson() => {
    'oneTipOneHandAllowed': oneTipOneHandAllowed,
    'lastManStanding': lastManStanding,
    'rooftopDirectOut': rooftopDirectOut,
    'disableLbw': disableLbw,
    'wideRuns': wideRuns,
    'noBallRuns': noBallRuns,
    'rebowlOnWide': rebowlOnWide,
    'rebowlOnNoBall': rebowlOnNoBall,
    'maxOversPerBowler': maxOversPerBowler,
    'customRules': customRules.map((r) => r.toJson()).toList(),
  };
}

class PlayerModel {
  int id;
  String name;
  bool isCaptain;
  int runsScored;
  int ballsFaced;
  int fours;
  int sixes;
  bool isOut;
  String? dismissalInfo;
  int ballsBowled;
  int runsConceded;
  int wicketsTaken;
  int maidens;

  PlayerModel({
    required this.id,
    required this.name,
    this.isCaptain = false,
    this.runsScored = 0,
    this.ballsFaced = 0,
    this.fours = 0,
    this.sixes = 0,
    this.isOut = false,
    this.dismissalInfo,
    this.ballsBowled = 0,
    this.runsConceded = 0,
    this.wicketsTaken = 0,
    this.maidens = 0,
  });

  double get strikeRate =>
      ballsFaced > 0 ? (runsScored * 100.0) / ballsFaced : 0.0;

  String get oversBowledFormatted {
    final overs = ballsBowled ~/ 6;
    final balls = ballsBowled % 6;
    return '$overs.$balls';
  }

  double get economyRate =>
      ballsBowled > 0 ? (runsConceded * 6.0) / ballsBowled : 0.0;

  double get mvpPoints =>
      (runsScored * 1.0) +
      (sixes * 2.0) +
      (fours * 1.0) +
      (wicketsTaken * 25.0) +
      (maidens * 15.0);

  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    return PlayerModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      name: json['name'] ?? 'Player',
      isCaptain: json['isCaptain'] ?? (json['name']?.toString().contains('(C)') ?? false),
      runsScored: json['runsScored'] ?? 0,
      ballsFaced: json['ballsFaced'] ?? 0,
      fours: json['fours'] ?? 0,
      sixes: json['sixes'] ?? 0,
      isOut: json['isOut'] ?? json['out'] ?? false,
      dismissalInfo: json['dismissalInfo'],
      ballsBowled: json['ballsBowled'] ?? 0,
      runsConceded: json['runsConceded'] ?? 0,
      wicketsTaken: json['wicketsTaken'] ?? 0,
      maidens: json['maidens'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'isCaptain': isCaptain,
    'runsScored': runsScored,
    'ballsFaced': ballsFaced,
    'fours': fours,
    'sixes': sixes,
    'isOut': isOut,
    'dismissalInfo': dismissalInfo,
    'ballsBowled': ballsBowled,
    'runsConceded': runsConceded,
    'wicketsTaken': wicketsTaken,
    'maidens': maidens,
  };
}

class TeamModel {
  int id;
  String name;
  String shortCode;
  String themeColor;
  List<PlayerModel> players;

  TeamModel({
    required this.id,
    required this.name,
    required this.shortCode,
    this.themeColor = '#10B981',
    required this.players,
  });

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    final rawPlayers = json['players'] as List? ?? [];
    return TeamModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      name: json['name'] ?? 'Team',
      shortCode: json['shortCode'] ?? 'TM',
      themeColor: json['themeColor'] ?? '#10B981',
      players: rawPlayers.map((p) => PlayerModel.fromJson(p)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'shortCode': shortCode,
    'themeColor': themeColor,
    'players': players.map((p) => p.toJson()).toList(),
  };
}

class BallEventModel {
  int? id;
  int? matchId;
  int ballNumberInMatch;
  int overNumber;
  int ballInOver;
  bool isLegalDelivery;
  int runsBatter;
  int extraRuns;
  String extraType; // NONE, WIDE, NO_BALL, BYE, LEG_BYE
  int totalRuns;
  bool isWicket;
  String? wicketType; // BOWLED, CAUGHT, ONE_TIP_ONE_HAND, RUN_OUT, ROOFTOP_LOST_BALL, STUMPED, HIT_WICKET
  String? strikerName;
  String? nonStrikerName;
  String? bowlerName;
  String? outPlayerName;
  String? commentary;
  String? shotZone;
  DateTime timestamp;

  BallEventModel({
    this.id,
    this.matchId,
    this.ballNumberInMatch = 0,
    required this.overNumber,
    required this.ballInOver,
    this.isLegalDelivery = true,
    this.runsBatter = 0,
    this.extraRuns = 0,
    this.extraType = 'NONE',
    int? totalRuns,
    this.isWicket = false,
    this.wicketType,
    this.strikerName,
    this.nonStrikerName,
    this.bowlerName,
    this.outPlayerName,
    this.commentary,
    this.shotZone,
    DateTime? timestamp,
  })  : totalRuns = totalRuns ?? (runsBatter + extraRuns),
        timestamp = timestamp ?? DateTime.now();

  String get shortLabel {
    if (isWicket) {
      if (wicketType == 'ONE_TIP_ONE_HAND') return '1T';
      return 'W';
    }
    if (extraType == 'WIDE') return '${extraRuns}Wd';
    if (extraType == 'NO_BALL') return '${runsBatter + extraRuns}Nb';
    if (extraType == 'BYE') return '${extraRuns}B';
    if (extraType == 'LEG_BYE') return '${extraRuns}LB';
    if (runsBatter == 0) return '●';
    return '$runsBatter';
  }

  factory BallEventModel.fromJson(Map<String, dynamic> json) {
    return BallEventModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      matchId: json['matchId'] is int ? json['matchId'] : int.tryParse('${json['matchId']}'),
      ballNumberInMatch: json['ballNumberInMatch'] ?? 0,
      overNumber: json['overNumber'] ?? 0,
      ballInOver: json['ballInOver'] ?? 1,
      isLegalDelivery: json['isLegalDelivery'] ?? (json['legalDelivery'] ?? true),
      runsBatter: json['runsBatter'] ?? 0,
      extraRuns: json['extraRuns'] ?? 0,
      extraType: json['extraType'] ?? 'NONE',
      totalRuns: json['totalRuns'] ?? ((json['runsBatter'] ?? 0) + (json['extraRuns'] ?? 0)),
      isWicket: json['isWicket'] ?? json['wicket'] ?? false,
      wicketType: json['wicketType'],
      strikerName: json['strikerName'],
      nonStrikerName: json['nonStrikerName'],
      bowlerName: json['bowlerName'],
      outPlayerName: json['outPlayerName'],
      commentary: json['commentary'],
      shotZone: json['shotZone'],
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse('${json['timestamp']}') ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'matchId': matchId,
    'ballNumberInMatch': ballNumberInMatch,
    'overNumber': overNumber,
    'ballInOver': ballInOver,
    'isLegalDelivery': isLegalDelivery,
    'runsBatter': runsBatter,
    'extraRuns': extraRuns,
    'extraType': extraType,
    'totalRuns': totalRuns,
    'isWicket': isWicket,
    'wicketType': wicketType,
    'strikerName': strikerName,
    'nonStrikerName': nonStrikerName,
    'bowlerName': bowlerName,
    'outPlayerName': outPlayerName,
    'commentary': commentary,
    'shotZone': shotZone,
    'timestamp': timestamp.toIso8601String(),
  };
}

class InningsModel {
  int id;
  int inningsNumber;
  String battingTeamName;
  String bowlingTeamName;
  int totalRuns;
  int wickets;
  int legalBallsBowled;
  int wideBalls;
  int noBalls;
  int byes;
  int legByes;
  String currentStrikerName;
  String currentNonStrikerName;
  String currentBowlerName;
  int? targetRuns;
  bool isCompleted;
  List<BallEventModel> ballEvents;

  InningsModel({
    required this.id,
    required this.inningsNumber,
    required this.battingTeamName,
    required this.bowlingTeamName,
    this.totalRuns = 0,
    this.wickets = 0,
    this.legalBallsBowled = 0,
    this.wideBalls = 0,
    this.noBalls = 0,
    this.byes = 0,
    this.legByes = 0,
    required this.currentStrikerName,
    required this.currentNonStrikerName,
    required this.currentBowlerName,
    this.targetRuns,
    this.isCompleted = false,
    required this.ballEvents,
  });

  String get oversFormatted {
    final overs = legalBallsBowled ~/ 6;
    final balls = legalBallsBowled % 6;
    return '$overs.$balls';
  }

  double get runRate {
    if (legalBallsBowled == 0) return 0.0;
    final overs = (legalBallsBowled ~/ 6) + ((legalBallsBowled % 6) / 6.0);
    return totalRuns / overs;
  }

  double? reqRunRate(int maxOvers) {
    if (targetRuns == null || isCompleted) return null;
    final totalBalls = maxOvers * 6;
    final remainingBalls = totalBalls - legalBallsBowled;
    final remainingRuns = targetRuns! - totalRuns;
    if (remainingBalls <= 0) return remainingRuns > 0 ? 99.9 : 0.0;
    return (remainingRuns * 6.0) / remainingBalls;
  }

  List<BallEventModel> get currentOverBalls {
    if (ballEvents.isEmpty) return [];
    final currentOverIdx = legalBallsBowled > 0 && (legalBallsBowled % 6 == 0)
        ? (legalBallsBowled ~/ 6) - 1
        : (legalBallsBowled ~/ 6);
    return ballEvents.where((b) => b.overNumber == currentOverIdx).toList();
  }

  int get currentOverRuns {
    return currentOverBalls.fold(0, (sum, b) => sum + b.totalRuns);
  }

  factory InningsModel.fromJson(Map<String, dynamic> json) {
    final rawEvents = json['ballEvents'] as List? ?? [];
    return InningsModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 1,
      inningsNumber: json['inningsNumber'] ?? 1,
      battingTeamName: json['battingTeamName'] ?? '',
      bowlingTeamName: json['bowlingTeamName'] ?? '',
      totalRuns: json['totalRuns'] ?? 0,
      wickets: json['wickets'] ?? 0,
      legalBallsBowled: json['legalBallsBowled'] ?? 0,
      wideBalls: json['wideBalls'] ?? 0,
      noBalls: json['noBalls'] ?? 0,
      byes: json['byes'] ?? 0,
      legByes: json['legByes'] ?? 0,
      currentStrikerName: json['currentStrikerName'] ?? '',
      currentNonStrikerName: json['currentNonStrikerName'] ?? '',
      currentBowlerName: json['currentBowlerName'] ?? '',
      targetRuns: json['targetRuns'],
      isCompleted: json['isCompleted'] ?? json['completed'] ?? false,
      ballEvents: rawEvents.map((b) => BallEventModel.fromJson(b)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'inningsNumber': inningsNumber,
    'battingTeamName': battingTeamName,
    'bowlingTeamName': bowlingTeamName,
    'totalRuns': totalRuns,
    'wickets': wickets,
    'legalBallsBowled': legalBallsBowled,
    'wideBalls': wideBalls,
    'noBalls': noBalls,
    'byes': byes,
    'legByes': legByes,
    'currentStrikerName': currentStrikerName,
    'currentNonStrikerName': currentNonStrikerName,
    'currentBowlerName': currentBowlerName,
    'targetRuns': targetRuns,
    'isCompleted': isCompleted,
    'ballEvents': ballEvents.map((b) => b.toJson()).toList(),
  };
}

class MatchModel {
  int id;
  String title;
  String venue;
  int totalOvers;
  int playersPerTeam;
  String tossWinner;
  String tossDecision;
  String status; // NOT_STARTED, FIRST_INNINGS, INNINGS_BREAK, SECOND_INNINGS, COMPLETED, FINISHED, TIED
  GullyRulesModel gullyRules;
  TeamModel teamA;
  TeamModel teamB;
  InningsModel? firstInnings;
  InningsModel? secondInnings;
  String? winnerTeamName;
  String? resultMessage;
  String? winMargin;
  String? playerOfTheMatch;
  DateTime createdAt;
  DateTime updatedAt;

  MatchModel({
    required this.id,
    this.title = 'Galli Premier League',
    this.venue = 'Main Street Turf',
    required this.totalOvers,
    required this.playersPerTeam,
    this.tossWinner = '',
    this.tossDecision = 'BAT',
    required this.status,
    required this.gullyRules,
    required this.teamA,
    required this.teamB,
    this.firstInnings,
    this.secondInnings,
    this.winnerTeamName,
    this.resultMessage,
    this.winMargin,
    this.playerOfTheMatch,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  InningsModel? get activeInnings {
    if (status == 'SECOND_INNINGS') return secondInnings;
    return firstInnings;
  }

  bool get isInningsBreak => status == 'INNINGS_BREAK';
  bool get isFinished => status == 'COMPLETED' || status == 'FINISHED' || status == 'TIED';
  bool get isSecondInnings => status == 'SECOND_INNINGS';

  TeamModel get battingTeam {
    final inn = activeInnings;
    if (inn == null) return teamA;
    return inn.battingTeamName == teamA.name ? teamA : teamB;
  }

  TeamModel get bowlingTeam {
    final inn = activeInnings;
    if (inn == null) return teamB;
    return inn.bowlingTeamName == teamA.name ? teamA : teamB;
  }

  PlayerModel? get currentStriker {
    final inn = activeInnings;
    if (inn == null) return null;
    return battingTeam.players.cast<PlayerModel?>().firstWhere(
      (p) => p?.name.trim().toLowerCase() == inn.currentStrikerName.trim().toLowerCase(),
      orElse: () => null,
    );
  }

  PlayerModel? get currentNonStriker {
    final inn = activeInnings;
    if (inn == null) return null;
    return battingTeam.players.cast<PlayerModel?>().firstWhere(
      (p) => p?.name.trim().toLowerCase() == inn.currentNonStrikerName.trim().toLowerCase(),
      orElse: () => null,
    );
  }

  PlayerModel? get currentBowler {
    final inn = activeInnings;
    if (inn == null) return null;
    return bowlingTeam.players.cast<PlayerModel?>().firstWhere(
      (p) => p?.name.trim().toLowerCase() == inn.currentBowlerName.trim().toLowerCase(),
      orElse: () => null,
    );
  }

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    return MatchModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 1,
      title: json['title'] ?? 'Galli Premier League',
      venue: json['venue'] ?? 'Main Street Turf',
      totalOvers: json['totalOvers'] ?? 5,
      playersPerTeam: json['playersPerTeam'] ?? 5,
      tossWinner: json['tossWinner'] ?? '',
      tossDecision: json['tossDecision'] ?? 'BAT',
      status: json['status'] ?? 'FIRST_INNINGS',
      gullyRules: GullyRulesModel.fromJson(json['gullyRules']),
      teamA: TeamModel.fromJson(json['teamA'] ?? {'id': 1, 'name': 'Mohalla Strikers', 'players': []}),
      teamB: TeamModel.fromJson(json['teamB'] ?? {'id': 2, 'name': 'Galli Blasters', 'players': []}),
      firstInnings: json['firstInnings'] != null ? InningsModel.fromJson(json['firstInnings']) : null,
      secondInnings: json['secondInnings'] != null ? InningsModel.fromJson(json['secondInnings']) : null,
      winnerTeamName: json['winnerTeamName'] ?? json['winnerTeam'],
      resultMessage: json['resultMessage'],
      winMargin: json['winMargin'],
      playerOfTheMatch: json['playerOfTheMatch'],
      createdAt: json['createdAt'] != null ? DateTime.tryParse('${json['createdAt']}') : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse('${json['updatedAt']}') : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'venue': venue,
    'totalOvers': totalOvers,
    'playersPerTeam': playersPerTeam,
    'tossWinner': tossWinner,
    'tossDecision': tossDecision,
    'status': status,
    'gullyRules': gullyRules.toJson(),
    'teamA': teamA.toJson(),
    'teamB': teamB.toJson(),
    'firstInnings': firstInnings?.toJson(),
    'secondInnings': secondInnings?.toJson(),
    'winnerTeamName': winnerTeamName,
    'resultMessage': resultMessage,
    'winMargin': winMargin,
    'playerOfTheMatch': playerOfTheMatch,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}
