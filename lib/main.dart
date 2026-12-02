import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/match_models.dart';
import 'screens/gully_loading_screen.dart';
import 'screens/innings_break_screen.dart';
import 'screens/live_scoring_screen.dart';
import 'screens/match_finish_screen.dart';
import 'screens/team_setup_screen.dart';
import 'services/cricket_service.dart';
import 'theme/colors.dart';
import 'widgets/celebration_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const GullyCricketApp());
}

class GullyCricketApp extends StatelessWidget {
  const GullyCricketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppThemeController.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'Galli Cricket Scoring',
          debugShowCheckedModeBanner: false,
          themeMode: AppThemeController.instance.themeMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF8FAFC),
            colorScheme: const ColorScheme.light(
              primary: AppColors.neonPurple,
              secondary: AppColors.neonCyan,
              surface: Colors.white,
            ),
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0C0E1B),
            colorScheme: const ColorScheme.dark(
              primary: AppColors.neonPurple,
              secondary: AppColors.neonCyan,
              surface: Color(0xFF16172E),
            ),
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
          ),
          home: const MainMatchCoordinator(),
        );
      },
    );
  }
}

class MainMatchCoordinator extends StatefulWidget {
  const MainMatchCoordinator({super.key});

  @override
  State<MainMatchCoordinator> createState() => _MainMatchCoordinatorState();
}

class _MainMatchCoordinatorState extends State<MainMatchCoordinator> {
  final CricketService _service = CricketService();

  MatchModel? _match;
  bool _showWelcomeScreen = true;
  bool _isActionLoading = false;

  // Celebration state
  bool _celebrationVisible = false;
  String _celebrationType = 'FOUR';
  String? _celebrationDetail;

  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    try {
      final active = await _service.getActiveMatch();
      if (mounted) {
        setState(() => _match = active);
      }
    } catch (e) {
      debugPrint('Error getting initial match: $e');
    }
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }

  Future<void> _syncMatchFromBackend() async {
    if (_match == null || _isActionLoading) return;
    try {
      final updated = await _service.getActiveMatch();
      if (updated != null && mounted) {
        setState(() => _match = updated);
      }
    } catch (_) {}
  }

  void _triggerCelebration(String type, {String? detail}) {
    setState(() {
      _celebrationVisible = true;
      _celebrationType = type;
      _celebrationDetail = detail;
    });
  }

  Future<void> _handleStartMatch(
    String teamAName,
    String teamBName,
    List<String> teamAPlayers,
    List<String> teamBPlayers,
    int totalOvers,
    String tossWinner,
    String tossDecision,
    GullyRulesModel gullyRules,
  ) async {
    setState(() {
      _isActionLoading = true;
    });

    final startTime = DateTime.now();
    final newMatch = await _service.createMatch(
      teamAName: teamAName,
      teamBName: teamBName,
      teamAPlayers: teamAPlayers,
      teamBPlayers: teamBPlayers,
      totalOvers: totalOvers,
      tossWinner: tossWinner,
      tossDecision: tossDecision,
      gullyRules: gullyRules,
    );

    final elapsed = DateTime.now().difference(startTime).inMilliseconds;
    final remaining = (1800 - elapsed).clamp(0, 1800);
    await Future.delayed(Duration(milliseconds: remaining));

    if (mounted) {
      setState(() {
        _match = newMatch;
        _isActionLoading = false;
      });
    }
  }

  Future<void> _handleRecordBall({
    int runsBatter = 0,
    int extraRuns = 0,
    String extraType = 'NONE',
    bool isWicket = false,
    String? wicketType,
    String? outPlayerName,
    String? nextBatterName,
    String? shotZone,
  }) async {
    if (_match == null) return;

    // Trigger celebrations
    if (isWicket) {
      if (wicketType == 'ONE_TIP_ONE_HAND') {
        _triggerCelebration('ONE_TIP_ONE_HAND', detail: 'Clean 1-Tip 1-Hand Street Catch!');
      } else {
        _triggerCelebration('WICKET', detail: '$wicketType down!');
      }
    } else if (runsBatter >= 6) {
      _triggerCelebration('SIX');
    } else if (runsBatter == 4) {
      _triggerCelebration('FOUR');
    }

    final updated = await _service.recordBall(
      _match!,
      runsBatter: runsBatter,
      extraRuns: extraRuns,
      extraType: extraType,
      isWicket: isWicket,
      wicketType: wicketType,
      outPlayerName: outPlayerName,
      nextBatterName: nextBatterName,
      shotZone: shotZone,
    );

    if (mounted) {
      setState(() => _match = updated);
      if (updated.isFinished) {
        Future.delayed(const Duration(milliseconds: 900), () {
          if (mounted) {
            _triggerCelebration('VICTORY', detail: updated.resultMessage);
          }
        });
      }
    }
  }

  Future<void> _handleSwapStrike() async {
    if (_match == null) return;
    final updated = await _service.swapStrike(_match!);
    if (mounted) setState(() => _match = updated);
  }

  Future<void> _handleChangeBowler(String bowlerName) async {
    if (_match == null) return;
    final updated = await _service.changeBowler(_match!, bowlerName);
    if (mounted) setState(() => _match = updated);
  }

  Future<void> _handleChangeBatter(bool isStriker, String batterName) async {
    if (_match == null) return;
    final updated = await _service.changeBatter(_match!, isStriker: isStriker, batterName: batterName);
    if (mounted) setState(() => _match = updated);
  }

  Future<void> _handleUndoBall() async {
    if (_match == null) return;
    final updated = await _service.undoBall(_match!);
    if (mounted) setState(() => _match = updated);
  }

  Future<void> _handleStartSecondInnings() async {
    if (_match == null) return;
    setState(() {
      _isActionLoading = true;
    });

    final startTime = DateTime.now();
    final updated = await _service.startSecondInnings(_match!);
    final elapsed = DateTime.now().difference(startTime).inMilliseconds;
    final remaining = (1800 - elapsed).clamp(0, 1800);
    await Future.delayed(Duration(milliseconds: remaining));

    if (mounted) {
      setState(() {
        _match = updated;
        _isActionLoading = false;
      });
    }
  }

  Future<void> _handleDeleteMatch() async {
    setState(() {
      _isActionLoading = true;
    });

    await _service.deleteMatch(_match?.id);
    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      setState(() {
        _match = null;
        _isActionLoading = false;
      });
    }
  }

  Future<void> _handleNewMatch() async {
    setState(() => _match = null);
  }

  Future<void> _handleAddPlayerToMatch(String teamName, String playerName) async {
    if (_match == null) return;
    final updated = await _service.addPlayerToActiveMatch(
      match: _match!,
      teamName: teamName,
      playerName: playerName,
    );
    if (updated != null && mounted) {
      setState(() => _match = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ Added "$playerName" to $teamName!'),
          backgroundColor: AppColors.turfGreenDark,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Initial Launch Welcome & Loading Page
    if (_showWelcomeScreen) {
      return GullyLoadingScreen(
        isWelcomePage: true,
        hasActiveMatch: _match != null,
        onNewMatch: _handleNewMatch,
        duration: const Duration(milliseconds: 2200),
        onAnimationComplete: () {
          if (mounted) {
            setState(() {
              _showWelcomeScreen = false;
            });
            _syncTimer ??= Timer.periodic(const Duration(seconds: 4), (_) => _syncMatchFromBackend());
          }
        },
      );
    }

    // 2. Main Application Flow
    return Stack(
      children: [
        // Primary Screen content
        if (_match == null)
          TeamSetupScreen(
            onStartMatch: _handleStartMatch,
            onShowWelcome: () => setState(() => _showWelcomeScreen = true),
          )
        else if (_match!.isInningsBreak)
          InningsBreakScreen(
            match: _match!,
            onStartSecondInnings: _handleStartSecondInnings,
            onNewMatch: _handleNewMatch,
            onDeleteMatch: _handleDeleteMatch,
          )
        else if (_match!.isFinished)
          MatchFinishScreen(
            match: _match!,
            onStartNewMatch: _handleNewMatch,
            onDeleteMatch: _handleDeleteMatch,
          )
        else
          LiveScoringScreen(
            match: _match!,
            onRecordBall: _handleRecordBall,
            onSwapStrike: _handleSwapStrike,
            onChangeBowler: _handleChangeBowler,
            onChangeBatter: _handleChangeBatter,
            onUndoBall: _handleUndoBall,
            onStartSecondInnings: _handleStartSecondInnings,
            onDeleteMatch: _handleDeleteMatch,
            onNewMatch: _handleNewMatch,
            onAddPlayer: _handleAddPlayerToMatch,
            onShowWelcome: () => setState(() => _showWelcomeScreen = true),
          ),

        // Action Loading Overlay for match setup transitions
        if (_isActionLoading)
          GullyLoadingScreen(
            duration: const Duration(milliseconds: 1400),
            onAnimationComplete: () {
              if (mounted) {
                setState(() => _isActionLoading = false);
              }
            },
          ),

        // Celebration Overlay
        if (_celebrationVisible)
          CelebrationOverlay(
            visible: _celebrationVisible,
            type: _celebrationType,
            detail: _celebrationDetail,
            onClose: () {
              if (mounted) setState(() => _celebrationVisible = false);
            },
          ),
      ],
    );
  }
}
