import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/colors.dart';

class PitchLoadingOverlay extends StatefulWidget {
  final bool visible;
  final String title;
  final String? subtitle;
  final int durationMs;
  final VoidCallback? onComplete;

  const PitchLoadingOverlay({
    super.key,
    required this.visible,
    this.title = 'Setting Up The Pitch...',
    this.subtitle,
    this.durationMs = 2300,
    this.onComplete,
  });

  @override
  State<PitchLoadingOverlay> createState() => _PitchLoadingOverlayState();
}

class _PitchLoadingOverlayState extends State<PitchLoadingOverlay>
    with TickerProviderStateMixin {
  // 1. Overall Progress & Duration (2.0 to 2.5s)
  late AnimationController _progressController;
  late Animation<double> _progressAnim;

  // 2. Subtle Cinematic Image Breathing Scale
  late AnimationController _zoomController;
  late Animation<double> _zoomAnim;

  // 3. Shimmer Sweep over Title & Artwork
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnim;

  // 4. Floating Sunlight Dust Particles
  final List<_DustParticle> _dustParticles = [];
  final Random _random = Random();

  // 5. Interactive Touch Ripples & Sparks
  final List<_TouchEffect> _touchEffects = [];

  // 6. Dynamic Loading Step Ticker
  int _statusIndex = 0;
  Timer? _statusTimer;

  static const List<String> _loadingStatuses = [
    '🏏 Marking boundary & chalk crease lines...',
    '⚡ Taping tennis ball for lethal reverse swing...',
    '🪙 Toss is up! Calling Heads or Tails...',
    '🚀 Pitch is ready! Street match starting...',
  ];

  @override
  void initState() {
    super.initState();

    // Progress Animation
    _progressController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.durationMs),
    );

    _progressAnim = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOutCubic,
    );

    _progressController.forward().then((_) {
      if (mounted && widget.onComplete != null) {
        widget.onComplete!();
      }
    });

    // Gentle Breathing Zoom (1.00 -> 1.04)
    _zoomController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.durationMs),
    );
    _zoomAnim = Tween<double>(begin: 1.0, end: 1.045).animate(
      CurvedAnimation(parent: _zoomController, curve: Curves.easeOutQuad),
    );
    _zoomController.forward();

    // Shimmer Sweep
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _shimmerAnim = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );

    // Generate Floating Dust Particles
    for (int i = 0; i < 24; i++) {
      _dustParticles.add(_DustParticle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        radius: _random.nextDouble() * 2.5 + 1.0,
        speed: _random.nextDouble() * 0.0015 + 0.0008,
        opacity: _random.nextDouble() * 0.5 + 0.2,
      ));
    }

    // Status message ticker
    final stepMs = (widget.durationMs / _loadingStatuses.length).round();
    _statusTimer = Timer.periodic(Duration(milliseconds: max(300, stepMs)), (t) {
      if (mounted) {
        setState(() {
          _statusIndex = (_statusIndex + 1) % _loadingStatuses.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    _progressController.dispose();
    _zoomController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _handleTap(TapDownDetails details) {
    if (!mounted) return;
    setState(() {
      _touchEffects.add(_TouchEffect(
        position: details.localPosition,
        createdAt: DateTime.now(),
        color: _random.nextBool() ? AppColors.coinGold : AppColors.coralRed,
      ));
      // Keep only recent touches
      if (_touchEffects.length > 8) {
        _touchEffects.removeAt(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _progressAnim,
      builder: (context, child) {
        // Smooth cross-fade out during the last 15% of duration
        final fadeOutThreshold = 0.88;
        final opacity = _progressAnim.value > fadeOutThreshold
            ? (1.0 - ((_progressAnim.value - fadeOutThreshold) / (1.0 - fadeOutThreshold))).clamp(0.0, 1.0)
            : 1.0;

        return Opacity(
          opacity: opacity,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _handleTap,
            child: Material(
              color: const Color(0xFF0D1117), // Deep cinematic background
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Blurred Background Glow (fills tall/wide screens seamlessly)
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/gully_loading.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withAlpha(160),
                    ),
                  ),

                  // 2. Main Hero Poster Image with Cinematic Zoom
                  Center(
                    child: Transform.scale(
                      scale: _zoomAnim.value,
                      child: AspectRatio(
                        aspectRatio: 819 / 1024,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                'assets/images/gully_loading.jpg',
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, err, stack) {
                                  // Fallback graceful banner if image is still mounting
                                  return Container(
                                    color: AppColors.turfGreenDark,
                                    child: const Center(
                                      child: Text(
                                        '🏏 Gully Cricket Scoring',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),

                              // Shimmer light sweep across the poster
                              AnimatedBuilder(
                                animation: _shimmerAnim,
                                builder: (context, _) {
                                  return CustomPaint(
                                    painter: _ShimmerSweepPainter(
                                      progress: _shimmerAnim.value,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3. Floating Golden Sunlight Dust Particles
                  CustomPaint(
                    painter: _DustParticlePainter(
                      particles: _dustParticles,
                      animationValue: _progressController.value,
                    ),
                  ),

                  // 4. Interactive Touch Ripples & Spark Emojis
                  ..._touchEffects.map((effect) {
                    final age = DateTime.now().difference(effect.createdAt).inMilliseconds;
                    if (age > 800) return const SizedBox.shrink();
                    final progress = (age / 800).clamp(0.0, 1.0);

                    return Positioned(
                      left: effect.position.dx - (40 * progress),
                      top: effect.position.dy - (40 * progress),
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 1.0 - progress,
                          child: Container(
                            width: 80 * progress,
                            height: 80 * progress,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: effect.color,
                                width: 2.5 * (1.0 - progress),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: effect.color.withAlpha(120),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                  // 5. Interactive Bottom Live Progress Bar & Gully Quotes
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: max(32.0, MediaQuery.of(context).padding.bottom + 16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Animated Glassmorphic Progress Container
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(180),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFFBBF24).withAlpha(120),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(100),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Progress bar track with active glowing gradient
                              Stack(
                                children: [
                                  Container(
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(30),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  FractionallySizedBox(
                                    widthFactor: _progressAnim.value.clamp(0.01, 1.0),
                                    child: Container(
                                      height: 12,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFFB800),
                                            Color(0xFFFF8F00),
                                            Color(0xFFFF5722),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFFFB800).withAlpha(180),
                                            blurRadius: 8,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // Progress Percentage & Live Street Cricket Status
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 250),
                                      child: Text(
                                        widget.subtitle ?? _loadingStatuses[_statusIndex],
                                        key: ValueKey<int>(_statusIndex),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFFEF3C7),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${(_progressAnim.value * 100).toInt()}%',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFFFBBF24),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 6),

                        // Interactive tip
                        Text(
                          'Tap anywhere to splash sparks ✨',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withAlpha(140),
                          ),
                        ),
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

// Model for interactive touch effects
class _TouchEffect {
  final Offset position;
  final DateTime createdAt;
  final Color color;

  _TouchEffect({
    required this.position,
    required this.createdAt,
    required this.color,
  });
}

// Model for ambient floating dust particles
class _DustParticle {
  double x;
  double y;
  final double radius;
  final double speed;
  final double opacity;

  _DustParticle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.opacity,
  });
}

class _DustParticlePainter extends CustomPainter {
  final List<_DustParticle> particles;
  final double animationValue;

  _DustParticlePainter({required this.particles, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (var p in particles) {
      final curY = ((p.y - (p.speed * 80 * animationValue)) % 1.0) * size.height;
      final curX = (p.x * size.width) + sin(curY * 0.02) * 8;

      paint.color = const Color(0xFFFDE047).withAlpha((p.opacity * 255).toInt());
      canvas.drawCircle(Offset(curX, curY), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DustParticlePainter oldDelegate) => true;
}

class _ShimmerSweepPainter extends CustomPainter {
  final double progress;

  _ShimmerSweepPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress < -0.5 || progress > 1.5) return;

    final rect = Offset.zero & size;
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withAlpha(0),
        Colors.white.withAlpha(50),
        Colors.white.withAlpha(100),
        Colors.white.withAlpha(50),
        Colors.white.withAlpha(0),
      ],
      stops: [
        (progress - 0.25).clamp(0.0, 1.0),
        (progress - 0.1).clamp(0.0, 1.0),
        progress.clamp(0.0, 1.0),
        (progress + 0.1).clamp(0.0, 1.0),
        (progress + 0.25).clamp(0.0, 1.0),
      ],
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..blendMode = BlendMode.screen;

    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _ShimmerSweepPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
