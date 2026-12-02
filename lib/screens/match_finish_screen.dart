import 'package:flutter/material.dart';
import '../models/match_models.dart';
import '../theme/colors.dart';
import '../widgets/modals.dart';
import '../widgets/turf_background.dart';

class MatchFinishScreen extends StatefulWidget {
  final MatchModel match;
  final VoidCallback onStartNewMatch;
  final VoidCallback onDeleteMatch;

  const MatchFinishScreen({
    super.key,
    required this.match,
    required this.onStartNewMatch,
    required this.onDeleteMatch,
  });

  @override
  State<MatchFinishScreen> createState() => _MatchFinishScreenState();
}

class _MatchFinishScreenState extends State<MatchFinishScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _trophyController;
  late Animation<double> _trophyBounce;

  @override
  void initState() {
    super.initState();
    _trophyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    _trophyBounce = Tween<double>(begin: 0, end: -12).animate(
      CurvedAnimation(parent: _trophyController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _trophyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inn1 = widget.match.firstInnings;
    final inn2 = widget.match.secondInnings;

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
              // 1. Striped Stadium Header
              TurfBackgroundWidget(
                height: 250,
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
                                Text('🏆', style: TextStyle(fontSize: 14)),
                                SizedBox(width: 6),
                                Text(
                                  'MATCH COMPLETED',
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
                                    builder: (_) => DeleteMatchModal(onConfirm: widget.onDeleteMatch),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppColors.wicketRed.withAlpha(200),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Text(
                                    '🗑️ Delete',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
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

                      // Glowing Golden Trophy
                      AnimatedBuilder(
                        animation: _trophyBounce,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(0, _trophyBounce.value),
                            child: const Text('🏆', style: TextStyle(fontSize: 56)),
                          );
                        },
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.match.resultMessage ?? 'Match Concluded!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.8,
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
                    // MVP Player of the Match Card
                    if (widget.match.playerOfTheMatch != null)
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: AppColors.goldTrophyGradient,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.sunGold.withAlpha(80),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Text('⭐', style: TextStyle(fontSize: 32)),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'PLAYER OF THE MATCH (MVP)',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textGold,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.match.playerOfTheMatch!,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),

                    // Head-to-Head Innings Comparison
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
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
                            'MATCH SUMMARY',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 12),

                          // 1st Innings Row
                          _buildInningsSummaryRow(
                            teamName: inn1?.battingTeamName ?? 'Team A',
                            runs: inn1?.totalRuns ?? 0,
                            wickets: inn1?.wickets ?? 0,
                            overs: inn1?.oversFormatted ?? '0.0',
                            isWinner: widget.match.winnerTeamName == inn1?.battingTeamName,
                          ),

                          const Divider(height: 20),

                          // 2nd Innings Row
                          _buildInningsSummaryRow(
                            teamName: inn2?.battingTeamName ?? 'Team B',
                            runs: inn2?.totalRuns ?? 0,
                            wickets: inn2?.wickets ?? 0,
                            overs: inn2?.oversFormatted ?? '0.0',
                            isWinner: widget.match.winnerTeamName == inn2?.battingTeamName,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Scorecard Button
                    OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => FullScorecardModal(match: widget.match),
                        );
                      },
                      icon: const Icon(Icons.analytics_outlined, color: AppColors.turfGreen),
                      label: const Text(
                        'View Full Match Scorecard',
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.turfGreen),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        side: const BorderSide(color: AppColors.turfGreen, width: 1.5),
                        backgroundColor: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Start New Match Button
                    ElevatedButton(
                      onPressed: widget.onStartNewMatch,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.coralRed,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 4,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('🏏  ', style: TextStyle(fontSize: 20)),
                          Text(
                            'START NEW GALLI MATCH',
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

  Widget _buildInningsSummaryRow({
    required String teamName,
    required int runs,
    required int wickets,
    required String overs,
    required bool isWinner,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    teamName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isWinner ? AppColors.turfGreenDark : AppColors.textPrimary,
                    ),
                  ),
                  if (isWinner) ...[
                    const SizedBox(width: 6),
                    const Text('👑', style: TextStyle(fontSize: 14)),
                  ],
                ],
              ),
              Text(
                '$overs Overs bowled',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        Text(
          '$runs / $wickets',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: isWinner ? AppColors.turfGreenDark : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
