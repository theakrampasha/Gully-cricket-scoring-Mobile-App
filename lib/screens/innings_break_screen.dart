import 'package:flutter/material.dart';
import '../models/match_models.dart';
import '../theme/colors.dart';
import '../widgets/modals.dart';
import '../widgets/turf_background.dart';

class InningsBreakScreen extends StatelessWidget {
  final MatchModel match;
  final VoidCallback onStartSecondInnings;
  final VoidCallback? onNewMatch;
  final VoidCallback? onDeleteMatch;

  const InningsBreakScreen({
    super.key,
    required this.match,
    required this.onStartSecondInnings,
    this.onNewMatch,
    this.onDeleteMatch,
  });

  @override
  Widget build(BuildContext context) {
    final inn1 = match.firstInnings;
    final totalRuns = inn1?.totalRuns ?? 0;
    final wickets = inn1?.wickets ?? 0;
    final oversFormatted = inn1?.oversFormatted ?? '0.0';
    final target = totalRuns + 1;
    final reqRunRate = (target / match.totalOvers).toStringAsFixed(2);

    final battingTeam = inn1?.battingTeamName == match.teamA.name ? match.teamA : match.teamB;
    final chasingTeam = inn1?.battingTeamName == match.teamA.name ? match.teamB : match.teamA;

    return ListenableBuilder(
      listenable: AppThemeController.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // Striped Stadium Turf Header
              TurfBackgroundWidget(
                height: 220,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              children: [
                                Text('🏁', style: TextStyle(fontSize: 14)),
                                SizedBox(width: 6),
                                Text(
                                  '1ST INNINGS COMPLETED',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => FullScorecardModal(match: match),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardBg,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.cardBorder.withAlpha(150)),
                                  ),
                                  child: Text(
                                    '📊 Scorecard',
                                    style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 11),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              ListenableBuilder(
                                listenable: AppThemeController.instance,
                                builder: (context, _) {
                                  final isDark = AppThemeController.instance.isDark;
                                  return InkWell(
                                    onTap: () => AppThemeController.instance.toggleTheme(),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardBg,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: AppColors.cardBorder.withAlpha(150)),
                                      ),
                                      child: Text(
                                        isDark ? '🌙' : '☀️',
                                        style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 11),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),

                      // Innings 1 score card
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(20),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              inn1?.battingTeamName.toUpperCase() ?? 'TEAM A',
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.turfGreen),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$totalRuns / $wickets',
                              style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                                height: 1.1,
                              ),
                            ),
                            Text(
                              '$oversFormatted of ${match.totalOvers} Overs • CRR: ${inn1?.runRate.toStringAsFixed(2)}',
                              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Target Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.teamAGradient,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.teamAOrange.withAlpha(80),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'CHASE TARGET FOR 2ND INNINGS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$target RUNS',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${chasingTeam.name} needs $target runs in ${match.totalOvers} overs (Req RR: $reqRunRate)',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: Colors.white.withAlpha(230)),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Top performers of 1st Innings
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(10),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '1st Innings Top Batters',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 10),
                          ...battingTeam.players.where((p) => p.runsScored > 0 || p.ballsFaced > 0).map((p) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                                  Text(
                                    '${p.runsScored}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.turfGreen),
                                  ),
                                  Text(
                                    ' (${p.ballsFaced}b • ${p.fours}x4 • ${p.sixes}x6 • SR ${p.strikeRate.toStringAsFixed(1)})',
                                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Start 2nd Innings Button
                    ElevatedButton(
                      onPressed: onStartSecondInnings,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.turfGreen,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 4,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('🏏  ', style: TextStyle(fontSize: 20)),
                          Text(
                            'START 2ND INNINGS CHASE',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (onNewMatch != null || onDeleteMatch != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (onNewMatch != null)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => NewMatchModal(onConfirm: onNewMatch!),
                                  );
                                },
                                icon: const Text('➕', style: TextStyle(fontSize: 14)),
                                label: const Text('New Match', style: TextStyle(fontWeight: FontWeight.bold)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.neonPurple,
                                  side: const BorderSide(color: AppColors.neonPurple),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                          if (onNewMatch != null && onDeleteMatch != null)
                            const SizedBox(width: 10),
                          if (onDeleteMatch != null)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => DeleteMatchModal(onConfirm: onDeleteMatch!),
                                  );
                                },
                                icon: const Text('🗑️', style: TextStyle(fontSize: 14)),
                                label: const Text('Delete Match', style: TextStyle(fontWeight: FontWeight.bold)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.wicketRed,
                                  side: const BorderSide(color: AppColors.wicketRed),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  },
);
}
}
