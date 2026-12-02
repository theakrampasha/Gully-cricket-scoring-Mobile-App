import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/colors.dart';

class CelebrationOverlay extends StatefulWidget {
  final bool visible;
  final String? type; // 'FOUR', 'SIX', 'ONE_TIP_ONE_HAND', 'WICKET', 'VICTORY'
  final String? detail;
  final VoidCallback onClose;

  const CelebrationOverlay({
    super.key,
    required this.visible,
    this.type,
    this.detail,
    required this.onClose,
  });

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with TickerProviderStateMixin {
  late AnimationController _mainAnimController;
  late Animation<double> _scaleAnim;
  late Animation<double> _rotateAnim;
  late Animation<double> _fadeAnim;

  late AnimationController _particleController;
  final List<_Particle> _particles = [];
  Timer? _autoDismissTimer;

  @override
  void initState() {
    super.initState();

    _mainAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleAnim = CurvedAnimation(
      parent: _mainAnimController,
      curve: Curves.elasticOut,
    );

    _rotateAnim = Tween<double>(begin: -0.08, end: 0.0).animate(
      CurvedAnimation(parent: _mainAnimController, curve: Curves.easeOut),
    );

    _fadeAnim = CurvedAnimation(
      parent: _mainAnimController,
      curve: Curves.easeIn,
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _initParticles();

    if (widget.visible) {
      _triggerCelebration();
    }
  }

  void _initParticles() {
    _particles.clear();
    final random = Random();
    for (int i = 0; i < 16; i++) {
      final angle = (i / 16.0) * 2 * pi;
      final speed = 120.0 + random.nextDouble() * 100.0;
      final size = 10.0 + random.nextDouble() * 14.0;
      final emojis = ['✨', '⭐', '💥', '🎉', '🔥'];
      final emoji = emojis[random.nextInt(emojis.length)];
      _particles.add(_Particle(angle: angle, speed: speed, size: size, emoji: emoji));
    }
  }

  void _triggerCelebration() {
    _mainAnimController.forward(from: 0);
    _particleController.forward(from: 0);

    final duration = (widget.type == 'WICKET' || widget.type == 'ONE_TIP_ONE_HAND')
        ? 1400
        : 2200;

    _autoDismissTimer?.cancel();
    _autoDismissTimer = Timer(Duration(milliseconds: duration), () {
      if (mounted && widget.visible) {
        _handleClose();
      }
    });
  }

  void _handleClose() {
    _mainAnimController.reverse().then((_) {
      widget.onClose();
    });
  }

  @override
  void didUpdateWidget(CelebrationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && !oldWidget.visible) {
      _initParticles();
      _triggerCelebration();
    }
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _mainAnimController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox.shrink();

    final type = widget.type ?? 'FOUR';

    Gradient gradient;
    String emoji;
    String title;
    String sub;

    switch (type) {
      case 'FOUR':
        gradient = AppColors.fourGradient;
        emoji = '⚡';
        title = 'CRACKING FOUR!';
        sub = 'Smashed straight through the covers!';
        break;
      case 'SIX':
        gradient = AppColors.sixGradient;
        emoji = '🚀';
        title = 'MAXIMUM! SIXER!';
        sub = 'Out of the gully! Over the neighbor\'s terrace!';
        break;
      case 'ONE_TIP_ONE_HAND':
        gradient = AppColors.oneTipGradient;
        emoji = '🧤';
        title = '1-TIP 1-HAND OUT!';
        sub = widget.detail ?? 'Authentic street catch on 1 bounce!';
        break;
      case 'WICKET':
        gradient = AppColors.wicketGradient;
        emoji = '💥';
        title = 'WICKET DOWN!';
        sub = widget.detail ?? 'Bails flying! What a breakthrough!';
        break;
      case 'VICTORY':
      default:
        gradient = AppColors.goldTrophyGradient;
        emoji = '🏆';
        title = 'CHAMPIONS!';
        sub = widget.detail ?? 'Glorious victory on the street!';
        break;
    }

    return Material(
      color: Colors.black.withAlpha(180),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Exploding particles
          ..._particles.map((p) {
            return AnimatedBuilder(
              animation: _particleController,
              builder: (context, child) {
                final progress = _particleController.value;
                final dist = p.speed * progress;
                final dx = cos(p.angle) * dist;
                final dy = sin(p.angle) * dist;
                final opacity = (1.0 - progress).clamp(0.0, 1.0);

                return Transform.translate(
                  offset: Offset(dx, dy),
                  child: Opacity(
                    opacity: opacity,
                    child: Text(p.emoji, style: TextStyle(fontSize: p.size)),
                  ),
                );
              },
            );
          }),

          // Main celebration banner card
          FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: RotationTransition(
                turns: _rotateAnim,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(90),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 54)),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        sub,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withAlpha(230),
                        ),
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: _handleClose,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(40),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Continue ➔',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Particle {
  final double angle;
  final double speed;
  final double size;
  final String emoji;

  _Particle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.emoji,
  });
}
