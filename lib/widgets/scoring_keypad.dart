import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/colors.dart';

class ScoringKeypad extends StatelessWidget {
  final Function({
    int runsBatter,
    int extraRuns,
    String extraType,
    bool isWicket,
    String? wicketType,
  }) onScoreBall;
  final VoidCallback onUndoBall;
  final VoidCallback onSwapStrike;
  final bool disabled;

  const ScoringKeypad({
    super.key,
    required this.onScoreBall,
    required this.onUndoBall,
    required this.onSwapStrike,
    this.disabled = false,
  });

  void _triggerHaptic() {
    HapticFeedback.lightImpact();
  }

  void _handleRun(int runs) {
    if (disabled) return;
    _triggerHaptic();
    onScoreBall(runsBatter: runs);
  }

  void _handleOneTipOut() {
    if (disabled) return;
    _triggerHaptic();
    onScoreBall(
      runsBatter: 0,
      isWicket: true,
      wicketType: 'ONE_TIP_ONE_HAND',
    );
  }

  void _showWicketModal(BuildContext context) {
    if (disabled) return;
    _triggerHaptic();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _WicketSelectionSheet(
        onSelectWicket: (type) {
          Navigator.pop(ctx);
          onScoreBall(
            runsBatter: 0,
            isWicket: true,
            wicketType: type,
          );
        },
      ),
    );
  }

  void _showExtrasModal(BuildContext context) {
    if (disabled) return;
    _triggerHaptic();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ExtrasSelectionSheet(
        onSelectExtra: (extraType) {
          Navigator.pop(ctx);
          onScoreBall(
            runsBatter: 0,
            extraRuns: 1,
            extraType: extraType,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        border: Border(
          top: BorderSide(color: AppColors.neonPurple.withAlpha(90), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(90),
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1: Primary Runs (0, 1, 2, 3)
          Row(
            children: [
              _buildRunBtn('0', 'DOT', () => _handleRun(0), isDot: true),
              const SizedBox(width: 8),
              _buildRunBtn('1', 'RUN', () => _handleRun(1)),
              const SizedBox(width: 8),
              _buildRunBtn('2', 'RUNS', () => _handleRun(2)),
              const SizedBox(width: 8),
              _buildRunBtn('3', 'RUNS', () => _handleRun(3)),
            ],
          ),

          const SizedBox(height: 10),

          // Row 2: Boundaries & Wickets (4 FOUR, 6 SIX, 1-TIP OUT, WICKET)
          Row(
            children: [
              // 4 FOUR
              _buildSpecialBtn(
                '4',
                '⚡ FOUR',
                AppColors.fourGradient,
                () => _handleRun(4),
              ),
              const SizedBox(width: 8),

              // 6 SIX
              _buildSpecialBtn(
                '6',
                '🚀 SIX',
                AppColors.sixGradient,
                () => _handleRun(6),
              ),
              const SizedBox(width: 8),

              // 1-TIP OUT (Gully shortcut)
              _buildSpecialBtn(
                '🧤',
                '1-TIP OUT',
                AppColors.oneTipGradient,
                _handleOneTipOut,
              ),
              const SizedBox(width: 8),

              // WICKET MODAL
              _buildSpecialBtn(
                '💥',
                'WICKET',
                AppColors.wicketGradient,
                () => _showWicketModal(context),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Row 3: Extras, Swap Strike & Undo
          Row(
            children: [
              _buildUtilityPill(
                '+ EXTRAS (Wd/Nb)',
                () => _showExtrasModal(context),
                bgColor: const Color(0xFF1B1D36),
                textColor: AppColors.neonCyan,
              ),
              const SizedBox(width: 8),
              _buildUtilityPill(
                '⇄ SWAP STRIKE',
                () {
                  _triggerHaptic();
                  onSwapStrike();
                },
                bgColor: const Color(0xFF1B1D36),
                textColor: AppColors.neonGreen,
              ),
              const SizedBox(width: 8),
              _buildUtilityPill(
                '↩ UNDO',
                () {
                  _triggerHaptic();
                  onUndoBall();
                },
                bgColor: const Color(0xFF1B1D36),
                textColor: AppColors.coralRed,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRunBtn(String number, String label, VoidCallback onTap, {bool isDot = false}) {
    return Expanded(
      child: Material(
        color: isDot ? const Color(0xFF191B33) : AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: disabled ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder, width: 1.2),
            ),
            child: Column(
              children: [
                Text(
                  number,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: isDot ? AppColors.textMuted : Colors.white,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialBtn(
    String top,
    String label,
    LinearGradient gradient,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: disabled ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: gradient.colors.first.withAlpha(80),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  top,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUtilityPill(
    String label,
    VoidCallback onTap, {
    required Color bgColor,
    required Color textColor,
  }) {
    return Expanded(
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: disabled ? null : onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: textColor.withAlpha(40)),
            ),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WicketSelectionSheet extends StatelessWidget {
  final Function(String wicketType) onSelectWicket;

  const _WicketSelectionSheet({required this.onSelectWicket});

  static const List<Map<String, String>> _wickets = [
    {
      'id': 'ONE_TIP_ONE_HAND',
      'label': 'One-Tip One-Hand',
      'emoji': '🧤',
      'desc': 'Street Catch! 1 bounce 1 hand',
    },
    {
      'id': 'BOWLED',
      'label': 'Clean Bowled',
      'emoji': '🎯',
      'desc': 'Stumps or bricks knocked flat!',
    },
    {
      'id': 'CAUGHT',
      'label': 'Caught Out',
      'emoji': '✋',
      'desc': 'Direct catch on the fly',
    },
    {
      'id': 'RUN_OUT',
      'label': 'Run Out',
      'emoji': '🏃',
      'desc': 'Short of the chalk crease line',
    },
    {
      'id': 'ROOFTOP_LOST_BALL',
      'label': 'Rooftop Direct Hit',
      'emoji': '🏠',
      'desc': 'Lost ball / window break = OUT!',
    },
    {
      'id': 'STUMPED',
      'label': 'Stumped',
      'emoji': '⚡',
      'desc': 'Out of crease by wicketkeeper',
    },
    {
      'id': 'HIT_WICKET',
      'label': 'Hit Wicket',
      'emoji': '💥',
      'desc': 'Stepped onto own stumps',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.wicketRed,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'HOW DID THE WICKET FALL?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white70),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._wickets.map((w) {
            return InkWell(
              onTap: () => onSelectWicket(w['id']!),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    Text(w['emoji']!, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w['label']!,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            w['desc']!,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textMuted),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ExtrasSelectionSheet extends StatelessWidget {
  final Function(String extraType) onSelectExtra;

  const _ExtrasSelectionSheet({required this.onSelectExtra});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.sunGold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'SELECT EXTRA (+1 RUN)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white70),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildExtraTile('WIDE BALL', 'WIDE', '+1 Run • Re-bowl delivery'),
          _buildExtraTile('NO BALL', 'NO_BALL', '+1 Run • Free hit delivery'),
          _buildExtraTile('BYES', 'BYE', '+1 Run • Batter missed delivery'),
          _buildExtraTile('LEG BYES', 'LEG_BYE', '+1 Run • Off batter body/pads'),
        ],
      ),
    );
  }

  Widget _buildExtraTile(String title, String type, String desc) {
    return InkWell(
      onTap: () => onSelectExtra(type),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    desc,
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.add_circle_outline, color: AppColors.neonPurple),
          ],
        ),
      ),
    );
  }
}
