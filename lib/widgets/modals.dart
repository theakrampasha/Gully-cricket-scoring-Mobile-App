import 'package:flutter/material.dart';
import '../models/match_models.dart';
import '../theme/colors.dart';

// 1. Next Batter Modal (When wicket falls)
class NextBatterModal extends StatefulWidget {
  final MatchModel match;
  final Function(String wicketType, String outPlayerName, String nextBatterName) onConfirm;

  const NextBatterModal({
    super.key,
    required this.match,
    required this.onConfirm,
  });

  @override
  State<NextBatterModal> createState() => _NextBatterModalState();
}

class _NextBatterModalState extends State<NextBatterModal> {
  String selectedWicketType = 'BOWLED';
  late String selectedOutPlayer;
  String? selectedIncomingBatter;

  @override
  void initState() {
    super.initState();
    final inn = widget.match.activeInnings;
    selectedOutPlayer = inn?.currentStrikerName ?? 'Striker';

    final battingTeam = widget.match.battingTeam;
    final available = battingTeam.players.where((p) {
      final name = p.name.trim().toLowerCase();
      final isCurrentStriker = name == inn?.currentStrikerName.trim().toLowerCase();
      final isCurrentNonStriker = name == inn?.currentNonStrikerName.trim().toLowerCase();
      return !p.isOut && !isCurrentStriker && !isCurrentNonStriker;
    }).toList();

    if (available.isNotEmpty) {
      selectedIncomingBatter = available.first.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inn = widget.match.activeInnings;
    final battingTeam = widget.match.battingTeam;
    final available = battingTeam.players.where((p) {
      final name = p.name.trim().toLowerCase();
      final isCurrentStriker = name == inn?.currentStrikerName.trim().toLowerCase();
      final isCurrentNonStriker = name == inn?.currentNonStrikerName.trim().toLowerCase();
      return !p.isOut && !isCurrentStriker && !isCurrentNonStriker;
    }).toList();

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppColors.cardBorder, width: 1.2),
      ),
      backgroundColor: AppColors.cardBg,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: AppColors.wicketBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Text('☝️', style: TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wicket Down!',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Select dismissal & incoming batter',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Who got out?
            Text(
              'WHO GOT OUT?',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildChoiceChip(
                    label: '${inn?.currentStrikerName} (Striker)',
                    isSelected: selectedOutPlayer == inn?.currentStrikerName,
                    onTap: () {
                      setState(() => selectedOutPlayer = inn?.currentStrikerName ?? '');
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildChoiceChip(
                    label: '${inn?.currentNonStrikerName} (Non-Striker)',
                    isSelected: selectedOutPlayer == inn?.currentNonStrikerName,
                    onTap: () {
                      setState(() => selectedOutPlayer = inn?.currentNonStrikerName ?? '');
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Dismissal Type
            Text(
              'HOW WERE THEY DISMISSED?',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                'BOWLED',
                'CAUGHT',
                'ONE_TIP_ONE_HAND',
                'RUN_OUT',
                'ROOFTOP_LOST_BALL',
                'STUMPED',
              ].map((type) {
                final label = type == 'ONE_TIP_ONE_HAND'
                    ? '🧤 1-Tip 1-Hand'
                    : type == 'ROOFTOP_LOST_BALL'
                        ? '🏠 Rooftop Hit'
                        : type;
                return ChoiceChip(
                  label: Text(label),
                  selected: selectedWicketType == type,
                  onSelected: (selected) {
                    if (selected) setState(() => selectedWicketType = type);
                  },
                  selectedColor: AppColors.wicketBg,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: selectedWicketType == type ? AppColors.wicketRed : AppColors.textSecondary,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Incoming Batter
            Text(
              'NEXT BATTER TO THE CREASE',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            if (available.isEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.dotBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'No more bench batters available (Last Man Stands / All Out)!',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: selectedIncomingBatter,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: AppColors.dotBg,
                ),
                items: available.map((p) {
                  return DropdownMenuItem<String>(
                    value: p.name,
                    child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => selectedIncomingBatter = val);
                },
              ),

            const SizedBox(height: 20),

            // Confirm Button
            ElevatedButton(
              onPressed: () {
                widget.onConfirm(
                  selectedWicketType,
                  selectedOutPlayer,
                  selectedIncomingBatter ?? '',
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.wicketRed,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text(
                'Confirm Wicket & Continue',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.wicketBg : AppColors.dotBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.wicketRed : AppColors.cardBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isSelected ? AppColors.wicketRed : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// 2. Bowler Selection Modal
class BowlerSelectionModal extends StatelessWidget {
  final MatchModel match;
  final Function(String bowlerName) onSelectBowler;

  const BowlerSelectionModal({
    super.key,
    required this.match,
    required this.onSelectBowler,
  });

  @override
  Widget build(BuildContext context) {
    final inn = match.activeInnings;
    final bowlingTeam = match.bowlingTeam;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppColors.cardBorder, width: 1.2),
      ),
      backgroundColor: AppColors.cardBg,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.neonPurple,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SELECT NEXT BOWLER',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text(
                        'Bowling attack for ${bowlingTeam.name}',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: bowlingTeam.players.length,
                itemBuilder: (ctx, idx) {
                  final p = bowlingTeam.players[idx];
                  final isCurrent = p.name.trim().toLowerCase() == inn?.currentBowlerName.trim().toLowerCase();

                  return InkWell(
                    onTap: () {
                      onSelectBowler(p.name);
                      Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isCurrent ? AppColors.sunGoldPale : AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isCurrent ? AppColors.sunGold : AppColors.cardBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: isCurrent ? AppColors.sunGold : AppColors.turfGreen,
                            child: Text(
                              p.name.isNotEmpty ? p.name[0].toUpperCase() : 'B',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                                ),
                                Text(
                                  '${p.oversBowledFormatted} ov • ${p.runsConceded} r • ${p.wicketsTaken} w',
                                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 3. Gully Rules Modal with Dynamic Add & Delete Customization
class GullyRulesModal extends StatefulWidget {
  final GullyRulesModel rules;
  final ValueChanged<GullyRulesModel>? onRulesChanged;

  const GullyRulesModal({
    super.key,
    required this.rules,
    this.onRulesChanged,
  });

  @override
  State<GullyRulesModal> createState() => _GullyRulesModalState();
}

class _GullyRulesModalState extends State<GullyRulesModal> {
  late GullyRulesModel _rules;

  @override
  void initState() {
    super.initState();
    _rules = widget.rules;
  }

  void _showAddRuleDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Text('➕ ', style: TextStyle(fontSize: 22)),
            Text(
              'Add Custom Strict Rule',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Rule Title *',
                  hintText: 'e.g. Balcony Hit = Out + 5 Penalty Runs',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.rule),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: InputDecoration(
                  labelText: 'Description / Penalty (Optional)',
                  hintText: 'e.g. Batter must fetch the ball from balcony',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.notes),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = titleController.text.trim();
              if (text.isEmpty) return;
              setState(() {
                _rules.addRule(
                  text.startsWith('⚡') || text.startsWith('🏏') || text.startsWith('🚗')
                      ? text
                      : '⚡ $text',
                  descController.text.trim(),
                );
              });
              widget.onRulesChanged?.call(_rules);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.turfGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Add Rule'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppThemeController.instance,
      builder: (context, _) {
        final isDark = AppThemeController.instance.isDark;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: AppColors.cardBorder, width: 1.2),
          ),
          backgroundColor: AppColors.cardBg,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500, maxHeight: 650),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.darkSurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('📜', style: TextStyle(fontSize: 24)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Strict Gully Rules',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'Add, toggle, or delete rules anytime',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: AppColors.textSecondary),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Theme Mode Selector Card (Responsive & Overflow-Proof)
                  Container(
                    margin: const EdgeInsets.only(top: 4, bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.cardBgElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        const Text('🎨', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'App Theme Mode',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        // Sleek segmented pill switch
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: AppColors.darkSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () => AppThemeController.instance.setTheme(ThemeMode.dark),
                                borderRadius: BorderRadius.circular(14),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.neonPurple : Colors.transparent,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('🌙', style: TextStyle(fontSize: 12)),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Dark',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? Colors.white : AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              InkWell(
                                onTap: () => AppThemeController.instance.setTheme(ThemeMode.light),
                                borderRadius: BorderRadius.circular(14),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: !isDark ? AppColors.neonPurple : Colors.transparent,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('☀️', style: TextStyle(fontSize: 12)),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Light',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: !isDark ? Colors.white : AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

              // Add Rule Action Button
              OutlinedButton.icon(
                onPressed: _showAddRuleDialog,
                icon: const Icon(Icons.add_circle_outline, color: AppColors.turfGreenDark),
                label: const Text(
                  '+ Add Custom Strict Rule',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.turfGreenDark,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.turfGreen, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: AppColors.turfGreenPale.withAlpha(120),
                ),
              ),

              const SizedBox(height: 12),
              const Divider(height: 1),

              // Rules List
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _rules.customRules.length,
                  separatorBuilder: (_, _) => const Divider(height: 1, indent: 8, endIndent: 8),
                  itemBuilder: (context, index) {
                    final rule = _rules.customRules[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Toggle switch
                          Switch(
                            value: rule.isEnabled,
                            activeColor: AppColors.turfGreen,
                            onChanged: (val) {
                              setState(() {
                                _rules.toggleRule(rule.id, val);
                              });
                              widget.onRulesChanged?.call(_rules);
                            },
                          ),
                          const SizedBox(width: 4),

                          // Text details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rule.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: rule.isEnabled
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted,
                                    decoration: rule.isEnabled
                                        ? TextDecoration.none
                                        : TextDecoration.lineThrough,
                                  ),
                                ),
                                if (rule.description.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      rule.description,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: rule.isEnabled
                                            ? AppColors.textSecondary
                                            : AppColors.textMuted.withAlpha(150),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          // Delete Rule Button (Can delete any rule!)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 20),
                            tooltip: 'Delete Rule',
                            onPressed: () {
                              setState(() {
                                _rules.deleteRule(rule.id);
                              });
                              widget.onRulesChanged?.call(_rules);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Removed rule "${rule.title}"'),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: const Color(0xFFEF4444),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Done button
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.turfGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                ),
                child: const Text(
                  'Save & Apply Rules',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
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

// 4. Delete Match Confirmation Modal
class DeleteMatchModal extends StatelessWidget {
  final VoidCallback onConfirm;

  const DeleteMatchModal({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppColors.adaptiveBorder, width: 1.2),
      ),
      backgroundColor: AppColors.adaptiveCardBg,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppColors.wicketBg,
                shape: BoxShape.circle,
              ),
              child: const Text('🗑️', style: TextStyle(fontSize: 28)),
            ),
            const SizedBox(height: 14),
            Text(
              'Reset & Delete Match?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.adaptiveTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This will erase all recorded scores, ball deliveries, and player figures. This action cannot be undone.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      side: BorderSide(color: AppColors.adaptiveBorder),
                    ),
                    child: Text('Cancel', style: TextStyle(color: AppColors.adaptiveTextSecondary)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    key: const Key('confirm_delete_match_button'),
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.wicketRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Delete Match', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 5. New Match Confirmation Modal
class NewMatchModal extends StatelessWidget {
  final VoidCallback onConfirm;

  const NewMatchModal({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppColors.adaptiveBorder, width: 1.2),
      ),
      backgroundColor: AppColors.adaptiveCardBg,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.neonPurple.withAlpha(50),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.neonPurple.withAlpha(120), width: 1.5),
              ),
              child: const Text('🏏', style: TextStyle(fontSize: 28)),
            ),
            const SizedBox(height: 14),
            Text(
              'Start a New Match?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.adaptiveTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This will finish or exit the current match and take you back to team setup to start a fresh match.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      side: BorderSide(color: AppColors.adaptiveBorder),
                    ),
                    child: Text('Cancel', style: TextStyle(color: AppColors.adaptiveTextSecondary)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    key: const Key('confirm_new_match_button'),
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.neonPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('New Match', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 5. Full Scorecard Modal
class FullScorecardModal extends StatelessWidget {
  final MatchModel match;

  const FullScorecardModal({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppColors.cardBorder, width: 1.2),
      ),
      backgroundColor: AppColors.cardBg,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: DefaultTabController(
        length: match.secondInnings != null ? 2 : 1,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  const Text('📊', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  const Text(
                    'Full Match Scorecard',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            TabBar(
              labelColor: AppColors.neonPurple,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.neonPurple,
              tabs: [
                Tab(text: '${match.firstInnings?.battingTeamName ?? "Team A"} (Inn 1)'),
                if (match.secondInnings != null)
                  Tab(text: '${match.secondInnings?.battingTeamName ?? "Team B"} (Inn 2)'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildInningsScorecard(match.firstInnings, match.teamA, match.teamB),
                  if (match.secondInnings != null)
                    _buildInningsScorecard(match.secondInnings, match.teamB, match.teamA),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInningsScorecard(InningsModel? inn, TeamModel bTeam, TeamModel fTeam) {
    if (inn == null) {
      return const Center(child: Text('Innings not started yet.'));
    }

    final battingPlayers = (inn.battingTeamName == match.teamA.name ? match.teamA : match.teamB).players;
    final bowlingPlayers = (inn.bowlingTeamName == match.teamA.name ? match.teamA : match.teamB).players;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Total Score Banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.turfGreenPale,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  inn.battingTeamName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.turfGreenDark),
                ),
                Text(
                  '${inn.totalRuns}/${inn.wickets} (${inn.oversFormatted} ov)',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.turfGreenDark),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Batting Table
          Row(
            children: [
              Expanded(flex: 4, child: Text('BATTER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted))),
              Expanded(child: Text('R', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted))),
              Expanded(child: Text('B', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted))),
              Expanded(child: Text('4s', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted))),
              Expanded(child: Text('6s', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted))),
              Expanded(flex: 2, child: Text('SR', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted))),
            ],
          ),
          const SizedBox(height: 6),
          ...battingPlayers.map((p) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        if (p.isOut)
                          Text(p.dismissalInfo ?? 'out', style: const TextStyle(fontSize: 10, color: AppColors.wicketRed))
                        else
                          const Text('not out', style: TextStyle(fontSize: 10, color: AppColors.turfGreen)),
                      ],
                    ),
                  ),
                  Expanded(child: Text('${p.runsScored}', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(child: Text('(${p.ballsFaced})', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, color: AppColors.textMuted))),
                  Expanded(child: Text('${p.fours}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 11))),
                  Expanded(child: Text('${p.sixes}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 11))),
                  Expanded(flex: 2, child: Text(p.strikeRate.toStringAsFixed(1), textAlign: TextAlign.right, style: const TextStyle(fontSize: 11))),
                ],
              ),
            );
          }),

          const Divider(height: 24),

          // Bowling Table
          Row(
            children: [
              Expanded(flex: 3, child: Text('BOWLER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted))),
              Expanded(child: Text('O', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted))),
              Expanded(child: Text('R', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted))),
              Expanded(child: Text('W', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.wicketRed))),
              Expanded(flex: 2, child: Text('ECON', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.textMuted))),
            ],
          ),
          const SizedBox(height: 6),
          ...bowlingPlayers.where((p) => p.ballsBowled > 0).map((p) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(flex: 3, child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                  Expanded(child: Text(p.oversBowledFormatted, textAlign: TextAlign.right, style: const TextStyle(fontSize: 12))),
                  Expanded(child: Text('${p.runsConceded}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 12))),
                  Expanded(child: Text('${p.wicketsTaken}', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.wicketRed))),
                  Expanded(flex: 2, child: Text(p.economyRate.toStringAsFixed(1), textAlign: TextAlign.right, style: const TextStyle(fontSize: 12))),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
