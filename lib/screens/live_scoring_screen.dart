import 'package:flutter/material.dart';
import '../models/match_models.dart';
import '../theme/colors.dart';
import '../widgets/modals.dart';
import '../widgets/scoring_keypad.dart';
import '../widgets/turf_background.dart';

class LiveScoringScreen extends StatefulWidget {
  final MatchModel match;
  final Function({
    int runsBatter,
    int extraRuns,
    String extraType,
    bool isWicket,
    String? wicketType,
    String? outPlayerName,
    String? nextBatterName,
    String? shotZone,
  }) onRecordBall;
  final VoidCallback onSwapStrike;
  final Function(String bowlerName) onChangeBowler;
  final Function(bool isStriker, String batterName) onChangeBatter;
  final VoidCallback onUndoBall;
  final VoidCallback onStartSecondInnings;
  final VoidCallback onDeleteMatch;
  final VoidCallback onNewMatch;
  final Function(String teamName, String playerName)? onAddPlayer;

  const LiveScoringScreen({
    super.key,
    required this.match,
    required this.onRecordBall,
    required this.onSwapStrike,
    required this.onChangeBowler,
    required this.onChangeBatter,
    required this.onUndoBall,
    required this.onStartSecondInnings,
    required this.onDeleteMatch,
    required this.onNewMatch,
    this.onAddPlayer,
    this.onShowWelcome,
  });

  final VoidCallback? onShowWelcome;

  @override
  State<LiveScoringScreen> createState() => _LiveScoringScreenState();
}

class _LiveScoringScreenState extends State<LiveScoringScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.35).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final match = widget.match;
    final activeInn = match.activeInnings;

    if (activeInn == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final striker = match.currentStriker;
    final nonStriker = match.currentNonStriker;
    final bowler = match.currentBowler;

    return ListenableBuilder(
      listenable: AppThemeController.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Top Striped Stadium Turf Scoreboard
                    _buildTurfScoreboard(context, activeInn),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        children: [
                          // Batters Card
                          _buildBattersCard(context, activeInn, striker, nonStriker),

                          const SizedBox(height: 10),

                          // Bowler Card
                          _buildBowlerCard(context, activeInn, bowler),

                          const SizedBox(height: 10),

                          // Over Ball Ticker
                          _buildOverTicker(activeInn),

                          const SizedBox(height: 10),

                          // Batting Lineup Roster
                          _buildLineupRosterCard(activeInn),

                          const SizedBox(height: 12),

                          // Quick Match Management Bar (New Match & Delete Match)
                          _buildMatchControlsCard(context),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Pinned Bottom Scoring Keypad (Zero Scrolling Required)
            ScoringKeypad(
              onScoreBall: ({
                int runsBatter = 0,
                int extraRuns = 0,
                String extraType = 'NONE',
                bool isWicket = false,
                String? wicketType,
              }) {
                if (isWicket && wicketType != 'ONE_TIP_ONE_HAND') {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => NextBatterModal(
                      match: match,
                      onConfirm: (wType, outPlayer, nextBatter) {
                        widget.onRecordBall(
                          runsBatter: runsBatter,
                          extraRuns: extraRuns,
                          extraType: extraType,
                          isWicket: true,
                          wicketType: wType,
                          outPlayerName: outPlayer,
                          nextBatterName: nextBatter,
                        );
                      },
                    ),
                  );
                } else {
                  widget.onRecordBall(
                    runsBatter: runsBatter,
                    extraRuns: extraRuns,
                    extraType: extraType,
                    isWicket: isWicket,
                    wicketType: wicketType,
                  );
                }
              },
              onSwapStrike: widget.onSwapStrike,
              onUndoBall: widget.onUndoBall,
              disabled: match.isFinished,
            ),
          ],
        ),
      ),
    );
      },
    );
  }

  Widget _buildTurfScoreboard(BuildContext context, InningsModel inn) {
    final match = widget.match;
    final reqRR = inn.reqRunRate(match.totalOvers);
    final is2ndInn = match.isSecondInnings;
    final target = inn.targetRuns ?? ((match.firstInnings?.totalRuns ?? 0) + 1);
    final ballsRemaining = (match.totalOvers * 6) - inn.legalBallsBowled;
    final runsNeeded = target - inn.totalRuns;

    return TurfBackgroundWidget(
      height: 230,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Nav Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Brand Pill + Pulsing Live Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Text('🏏', style: TextStyle(fontSize: 14)),
                      const SizedBox(width: 6),
                      Text(
                        inn.battingTeamName,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                      ),
                      const SizedBox(width: 8),
                      // Animated pulsing live dot
                      AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _pulseAnim.value,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.wicketRed,
                                shape: BoxShape.circle,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'LIVE',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.wicketRed),
                      ),
                    ],
                  ),
                ),

                // Top right action buttons: New Match, Delete, Scorecard, Rules, Theme Toggle
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // New Match Button
                        _buildPillBtn(
                          '➕ New',
                          () {
                            showDialog(
                              context: context,
                              builder: (_) => NewMatchModal(onConfirm: widget.onNewMatch),
                            );
                          },
                          color: AppColors.neonPurple.withAlpha(200),
                        ),
                        const SizedBox(width: 5),

                        // Delete Match Button
                        _buildPillBtn(
                          '🗑️ Delete',
                          () {
                            showDialog(
                              context: context,
                              builder: (_) => DeleteMatchModal(onConfirm: widget.onDeleteMatch),
                            );
                          },
                          color: AppColors.wicketRed.withAlpha(220),
                        ),
                        const SizedBox(width: 5),

                        // Scorecard Button
                        _buildPillBtn('📊 Scorecard', () {
                          showDialog(
                            context: context,
                            builder: (_) => FullScorecardModal(match: match),
                          );
                        }),
                        const SizedBox(width: 5),

                        // Rules Button
                        _buildPillBtn('📜 Rules', () {
                          showDialog(
                            context: context,
                            builder: (_) => GullyRulesModal(
                              rules: match.gullyRules,
                              onRulesChanged: (updated) {
                                setState(() {
                                  match.gullyRules = updated;
                                });
                              },
                            ),
                          );
                        }),
                        const SizedBox(width: 5),

                        // Theme Toggle
                        ListenableBuilder(
                          listenable: AppThemeController.instance,
                          builder: (context, _) {
                            final isDark = AppThemeController.instance.isDark;
                            return _buildPillBtn(
                              isDark ? '🌙' : '☀️',
                              () => AppThemeController.instance.toggleTheme(),
                            );
                          },
                        ),
                        if (widget.onShowWelcome != null) ...[
                          const SizedBox(width: 5),
                          _buildPillBtn('🏠 Home', widget.onShowWelcome!),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Target Banner in 2nd Innings
            if (is2ndInn)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.sunGold,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(30),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🎯 ', style: TextStyle(fontSize: 12)),
                    Text(
                      'TARGET: $target RUNS • NEED ${runsNeeded > 0 ? runsNeeded : 0} FROM ${ballsRemaining > 0 ? ballsRemaining : 0} BALLS',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),

            // Main Score Display Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Score & Wickets
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${inn.totalRuns}',
                      style: const TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                    Text(
                      ' / ${inn.wickets}',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withAlpha(230),
                      ),
                    ),
                  ],
                ),

                // Overs & Run Rate
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(50),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Overs: ${inn.oversFormatted} / ${match.totalOvers}.0',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'CRR: ${inn.runRate.toStringAsFixed(2)}${reqRR != null ? " • RRR: ${reqRR.toStringAsFixed(2)}" : ""}',
                      style: TextStyle(
                        color: Colors.white.withAlpha(230),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPillBtn(String label, VoidCallback onTap, {Color? color}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color ?? AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder.withAlpha(160)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color != null ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildBattersCard(
    BuildContext context,
    InningsModel inn,
    PlayerModel? striker,
    PlayerModel? nonStriker,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(50),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.neonPurple,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Batting Crease',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
              ),
              const Spacer(),
              InkWell(
                onTap: widget.onSwapStrike,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.neonPurple.withAlpha(120)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.swap_horiz, size: 14, color: AppColors.neonPurple),
                      SizedBox(width: 4),
                      Text(
                        'Swap Strike',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.neonPurple),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Striker Row
          _buildBatterRow(
            context: context,
            name: inn.currentStrikerName,
            isStriker: true,
            player: striker,
          ),

          const Divider(height: 16),

          // Non-Striker Row
          _buildBatterRow(
            context: context,
            name: inn.currentNonStrikerName,
            isStriker: false,
            player: nonStriker,
          ),
        ],
      ),
    );
  }

  void _showChangeBatterPicker(BuildContext context, bool isStriker) {
    final match = widget.match;
    final inn = match.activeInnings;
    if (inn == null) return;

    final otherName = isStriker ? inn.currentNonStrikerName : inn.currentStrikerName;
    final available = match.battingTeam.players.where((p) => p.name != otherName && !p.isOut).toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Text('🏏 ', style: TextStyle(fontSize: 20)),
            Expanded(
              child: Text(
                'Select ${isStriker ? "Striker Batter" : "Non-Striker Batter"}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: available.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('No other bench batters available.'),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: available.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final p = available[i];
                    final isCurrent = p.name == (isStriker ? inn.currentStrikerName : inn.currentNonStrikerName);
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      leading: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isCurrent ? AppColors.turfGreenPale : Colors.grey[100],
                          shape: BoxShape.circle,
                        ),
                        child: Text(isCurrent ? '⭐' : '👤', style: const TextStyle(fontSize: 14)),
                      ),
                      title: Text(
                        p.name,
                        style: TextStyle(
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                          color: isCurrent ? AppColors.turfGreenDark : AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text('${p.runsScored} runs (${p.ballsFaced} balls)'),
                      trailing: isCurrent
                          ? const Icon(Icons.check_circle, color: AppColors.turfGreen, size: 20)
                          : const Icon(Icons.chevron_right, size: 18),
                      onTap: () {
                        widget.onChangeBatter(isStriker, p.name);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildBatterRow({
    required BuildContext context,
    required String name,
    required bool isStriker,
    PlayerModel? player,
  }) {
    return InkWell(
      onTap: () => _showChangeBatterPicker(context, isStriker),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          children: [
            if (isStriker)
              const Padding(
                padding: EdgeInsets.only(right: 6),
                child: Text('🏏', style: TextStyle(fontSize: 14)),
              )
            else
              const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        name + (isStriker ? ' *' : ''),
                        style: TextStyle(
                          fontWeight: isStriker ? FontWeight.w900 : FontWeight.w600,
                          fontSize: 14,
                          color: isStriker ? AppColors.textPrimary : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(Icons.edit, size: 12, color: Colors.grey[400]),
                    ],
                  ),
                  const SizedBox(height: 3),
                  if (player != null)
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: player.strikeRate >= 150
                                ? AppColors.neonGreen.withAlpha(40)
                                : player.strikeRate >= 100
                                    ? AppColors.neonCyan.withAlpha(40)
                                    : AppColors.electricGold.withAlpha(40),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: player.strikeRate >= 150
                                  ? AppColors.neonGreen.withAlpha(120)
                                  : player.strikeRate >= 100
                                      ? AppColors.neonCyan.withAlpha(120)
                                      : AppColors.electricGold.withAlpha(120),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            'SR ${player.strikeRate.toStringAsFixed(1)}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: player.strikeRate >= 150
                                  ? AppColors.neonGreen
                                  : player.strikeRate >= 100
                                      ? AppColors.neonCyan
                                      : AppColors.electricGold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${player.fours}x4 • ${player.sixes}x6',
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${player?.runsScored ?? 0}',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                    ),
                    Text(
                      ' (${player?.ballsFaced ?? 0})',
                      style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                  ],
                ),
                if (player != null && player.ballsFaced > 0)
                  Text(
                    '${player.strikeRate.toStringAsFixed(1)} SR',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: player.strikeRate >= 150
                          ? AppColors.neonGreen
                          : player.strikeRate >= 100
                              ? AppColors.neonCyan
                              : AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBowlerCard(BuildContext context, InningsModel inn, PlayerModel? bowler) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(50),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.sunGoldPale,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text('⚾', style: TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      inn.currentBowlerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '• Bowling',
                      style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${bowler?.oversBowledFormatted ?? "0.0"} ov • ${bowler?.runsConceded ?? 0} r • ${bowler?.wicketsTaken ?? 0} w • Econ: ${bowler?.economyRate.toStringAsFixed(1) ?? "0.0"}',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => BowlerSelectionModal(
                  match: widget.match,
                  onSelectBowler: widget.onChangeBowler,
                ),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Row(
                children: [
                  Icon(Icons.sports_cricket, size: 14, color: AppColors.neonPurple),
                  SizedBox(width: 4),
                  Text(
                    'Change',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.neonPurple),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverTicker(InningsModel inn) {
    final recentBalls = inn.currentOverBalls;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(50),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text(
            'This Over',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
          ),
          const Spacer(),
          if (recentBalls.isEmpty)
            Text('Over starting...', style: TextStyle(fontSize: 12, color: AppColors.textMuted))
          else
            Wrap(
              spacing: 6,
              children: recentBalls.map((b) => _buildBallBubble(b)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildBallBubble(BallEventModel b) {
    Color bg = AppColors.dotBg;
    Color textCol = AppColors.dotText;
    Color border = AppColors.cardBorder;

    if (b.isWicket) {
      bg = AppColors.wicketBg;
      textCol = AppColors.wicketText;
      border = AppColors.wicketBorder;
    } else if (b.extraType == 'WIDE' || b.extraType == 'NO_BALL') {
      bg = AppColors.extraBg;
      textCol = AppColors.extraText;
      border = AppColors.extraBorder;
    } else if (b.runsBatter == 4) {
      bg = AppColors.runFourBg;
      textCol = AppColors.runFourText;
      border = AppColors.runFourBorder;
    } else if (b.runsBatter >= 6) {
      bg = AppColors.runSixBg;
      textCol = AppColors.runSixText;
      border = AppColors.runSixBorder;
    } else if (b.runsBatter > 0) {
      bg = AppColors.runSingleBg;
      textCol = AppColors.runSingleText;
      border = AppColors.runSingleBorder;
    }

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border),
      ),
      child: Center(
        child: Text(
          b.shortLabel,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: textCol,
          ),
        ),
      ),
    );
  }

  void _showAddPlayerMidMatchDialog(BuildContext context, String teamName) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.turfGreenPale,
                shape: BoxShape.circle,
              ),
              child: const Text('🏏', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Add Player to $teamName',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'A late street cricketer joined? Add them to the team lineup:',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: 'e.g., Sonu, Rocky, Sharma Ji',
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                filled: true,
                fillColor: AppColors.background,
              ),
              onSubmitted: (val) {
                final trimmed = val.trim();
                if (trimmed.isNotEmpty) {
                  Navigator.pop(ctx);
                  widget.onAddPlayer?.call(teamName, trimmed);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              final val = controller.text.trim();
              if (val.isNotEmpty) {
                Navigator.pop(ctx);
                widget.onAddPlayer?.call(teamName, val);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.turfGreen,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Add to Match', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildLineupRosterCard(InningsModel inn) {
    final battingTeam = widget.match.battingTeam;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(50),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${battingTeam.name} Batting Lineup',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
              ),
              Row(
                children: [
                  Text(
                    '${battingTeam.players.where((p) => p.isOut).length}/${battingTeam.players.length} Wickets',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.wicketRed),
                  ),
                  if (widget.onAddPlayer != null) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _showAddPlayerMidMatchDialog(context, battingTeam.name),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.darkSurface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.neonPurple.withAlpha(120)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_add, size: 12, color: AppColors.neonPurple),
                            SizedBox(width: 4),
                            Text('+ Player', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.neonPurple)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...battingTeam.players.map((p) {
            final isStriker = p.name.trim().toLowerCase() == inn.currentStrikerName.trim().toLowerCase();
            final isNonStriker = p.name.trim().toLowerCase() == inn.currentNonStrikerName.trim().toLowerCase();
            final isCrease = isStriker || isNonStriker;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: p.isOut
                        ? AppColors.wicketBg
                        : isCrease
                            ? AppColors.neonPurple.withAlpha(60)
                            : AppColors.darkSurface,
                    child: Text(
                      p.isOut ? '✕' : isStriker ? '🏏' : isNonStriker ? '🏃' : '•',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: p.isOut
                            ? AppColors.wicketRed
                            : isCrease
                                ? AppColors.neonPurple
                                : AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name + (isStriker ? ' (Striker)' : isNonStriker ? ' (Non-Striker)' : ''),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isCrease ? FontWeight.bold : FontWeight.w500,
                            color: p.isOut ? AppColors.textMuted : Colors.white,
                            decoration: p.isOut ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        if (p.isOut)
                          Text(
                            p.dismissalInfo ?? 'Dismissed',
                            style: const TextStyle(fontSize: 10, color: AppColors.wicketRed),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${p.runsScored} (${p.ballsFaced})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: p.isOut ? AppColors.textMuted : Colors.white,
                        ),
                      ),
                      if (p.ballsFaced > 0)
                        Text(
                          'SR: ${p.strikeRate.toStringAsFixed(1)}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: p.strikeRate >= 150
                                ? AppColors.neonGreen
                                : p.strikeRate >= 100
                                    ? AppColors.neonCyan
                                    : AppColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMatchControlsCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.adaptiveCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.adaptiveBorder, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.neonPurple.withAlpha(40),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('⚙️', style: TextStyle(fontSize: 14)),
              ),
              const SizedBox(width: 8),
              Text(
                'Match Controls',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.adaptiveTextPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('new_match_card_button'),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => NewMatchModal(onConfirm: widget.onNewMatch),
                    );
                  },
                  icon: const Text('➕', style: TextStyle(fontSize: 14)),
                  label: const Text(
                    'New Match',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.neonPurple,
                    side: const BorderSide(color: AppColors.neonPurple, width: 1.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('delete_match_card_button'),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => DeleteMatchModal(onConfirm: widget.onDeleteMatch),
                    );
                  },
                  icon: const Text('🗑️', style: TextStyle(fontSize: 14)),
                  label: const Text(
                    'Delete Match',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.wicketRed,
                    side: const BorderSide(color: AppColors.wicketRed, width: 1.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
