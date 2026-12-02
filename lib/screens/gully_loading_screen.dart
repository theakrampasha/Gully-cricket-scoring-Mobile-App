import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/colors.dart';

class GullyLoadingScreen extends StatefulWidget {
  final Duration duration;
  final VoidCallback onAnimationComplete;
  final bool isWelcomePage;
  final bool hasActiveMatch;
  final VoidCallback? onNewMatch;

  const GullyLoadingScreen({
    super.key,
    this.duration = const Duration(milliseconds: 2200),
    required this.onAnimationComplete,
    this.isWelcomePage = false,
    this.hasActiveMatch = false,
    this.onNewMatch,
  });

  @override
  State<GullyLoadingScreen> createState() => _GullyLoadingScreenState();
}

class _GullyLoadingScreenState extends State<GullyLoadingScreen>
    with TickerProviderStateMixin {
  // 1. Master Progress (2.2s countdown)
  late AnimationController _masterController;
  late Animation<double> _progressAnim;

  // 2. Cinematic Camera Breathing (1.0 -> 1.04)
  late AnimationController _zoomController;
  late Animation<double> _zoomAnim;

  // 3. Full-Screen Sunlight Shimmer Sweep
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnim;

  // 4. Cricket Ball Spin Animation
  late AnimationController _ballSpinController;

  // 5. Enter button pulsing glow
  late AnimationController _enterButtonPulseController;
  late Animation<double> _enterButtonScale;

  // 6. Interactive Touch Bursts
  final List<_InteractiveSpark> _sparks = [];
  final Random _random = Random();

  // 7. Floating Sunlight Dust Motes
  final List<_SunMote> _motes = [];

  bool _hasStarted = false;
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();

    _masterController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _progressAnim = CurvedAnimation(
      parent: _masterController,
      curve: Curves.easeInOutCubic,
    );

    _zoomController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _zoomAnim = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _zoomController, curve: Curves.easeOutQuad),
    );

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _shimmerAnim = Tween<double>(begin: -0.5, end: 1.8).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );

    _ballSpinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();

    _enterButtonPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _enterButtonScale = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _enterButtonPulseController, curve: Curves.easeInOut),
    );

    for (int i = 0; i < 35; i++) {
      _motes.add(_SunMote(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        radius: _random.nextDouble() * 2.8 + 1.2,
        speed: _random.nextDouble() * 0.0016 + 0.0008,
        opacity: _random.nextDouble() * 0.6 + 0.25,
      ));
    }

    // Start only when the frame has rendered on screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startAnimation();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/images/gully_loading.jpg'), context);
  }

  void _startAnimation() {
    if (_hasStarted) return;
    _hasStarted = true;

    _shimmerController.repeat();
    _zoomController.forward();
    _masterController.forward().then((_) {
      if (mounted) {
        setState(() {
          _isCompleted = true;
        });
        if (!widget.isWelcomePage) {
          widget.onAnimationComplete();
        }
      }
    });
  }

  @override
  void dispose() {
    _masterController.dispose();
    _zoomController.dispose();
    _shimmerController.dispose();
    _ballSpinController.dispose();
    _enterButtonPulseController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (!mounted) return;
    setState(() {
      final emojis = ['🏏', '⚡', '🔥', '✨', '⭐', '🏆', '🎯'];
      final chosenEmoji = emojis[_random.nextInt(emojis.length)];

      _sparks.add(_InteractiveSpark(
        position: details.localPosition,
        createdAt: DateTime.now(),
        emoji: chosenEmoji,
        color: _random.nextBool()
            ? const Color(0xFFFBBF24)
            : const Color(0xFFFF5252),
      ));

      if (_sparks.length > 15) {
        _sparks.removeAt(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progressAnim,
      builder: (context, _) {
        final opacity = widget.isWelcomePage
            ? 1.0
            : (_progressAnim.value > 0.92
                ? (1.0 - ((_progressAnim.value - 0.92) / 0.08)).clamp(0.0, 1.0)
                : 1.0);

        final percentInt = (_progressAnim.value * 100).toInt().clamp(0, 100);

        return Opacity(
          opacity: opacity,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _onTapDown,
            onTap: () {
              if (widget.isWelcomePage && (_isCompleted || percentInt >= 100)) {
                widget.onAnimationComplete();
              }
            },
            child: Scaffold(
              backgroundColor: const Color(0xFF0C1017),
              body: Stack(
                fit: StackFit.expand,
                children: [
                  // 1. FULL SCREEN AMBIENT BACKDROP (Edge-to-Edge on ALL phone aspect ratios)
                  Positioned.fill(
                    child: Transform.scale(
                      scale: _zoomAnim.value * 1.08,
                      child: Image.asset(
                        'assets/images/gully_loading.jpg',
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                        errorBuilder: (ctx, err, stack) => Container(
                          color: const Color(0xFF0C1017),
                        ),
                      ),
                    ),
                  ),

                  // 2. CRISP FOREGROUND POSTER (Perfect aspect ratio framing, 0% crop)
                  Positioned.fill(
                    child: Center(
                      child: Transform.scale(
                        scale: _zoomAnim.value,
                        child: Image.asset(
                          'assets/images/gully_loading.jpg',
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                          errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),

                  // 3. Full-Screen Sunlight Shimmer Flare
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _shimmerAnim,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _ShimmerPainter(
                            progress: _shimmerAnim.value,
                          ),
                        );
                      },
                    ),
                  ),

                  // 4. Floating Sunlight Dust Motes (Across entire screen)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _SunMotePainter(
                        motes: _motes,
                        progress: _masterController.value,
                      ),
                    ),
                  ),

                  // 5. Interactive Touch Ripples & Spark Emojis
                  ..._sparks.map((spark) {
                    final ageMs = DateTime.now().difference(spark.createdAt).inMilliseconds;
                    if (ageMs > 900) return const SizedBox.shrink();
                    final p = (ageMs / 900).clamp(0.0, 1.0);

                    return Positioned(
                      left: spark.position.dx - (35 * p),
                      top: spark.position.dy - (35 * p) - (25 * p),
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 1.0 - p,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 70 * p,
                                height: 70 * p,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: spark.color,
                                    width: 2.5 * (1.0 - p),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: spark.color.withAlpha(140),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                spark.emoji,
                                style: TextStyle(
                                  fontSize: 18 + (10 * (1.0 - p)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  // 6. TOP BAR FOR WELCOME SCREEN (Brand & Mode Switcher)
                  if (widget.isWelcomePage)
                    SafeArea(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withAlpha(200),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: const Color(0xFFFBBF24).withAlpha(160)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('🏏', style: TextStyle(fontSize: 16)),
                                    SizedBox(width: 6),
                                    Text(
                                      'Galli Cricket Scoring',
                                      style: TextStyle(
                                        color: Color(0xFFFDE047),
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ListenableBuilder(
                                listenable: AppThemeController.instance,
                                builder: (context, _) {
                                  final isDark = AppThemeController.instance.isDark;
                                  return InkWell(
                                    onTap: () => AppThemeController.instance.toggleTheme(),
                                    borderRadius: BorderRadius.circular(18),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withAlpha(200),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: Colors.white.withAlpha(150)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(isDark ? '🌙' : '☀️', style: const TextStyle(fontSize: 14)),
                                          const SizedBox(width: 6),
                                          Text(
                                            isDark ? 'Dark' : 'Light',
                                            style: TextStyle(
                                              color: isDark ? const Color(0xFFFBBF24) : Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // 7. PROMINENT "DEVELOPED BY AKRAM PASHA", PROGRESS BAR & ACTION BUTTON
                  SafeArea(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // "Developed by Akram Pasha" Prominent Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(200),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: const Color(0xFFFBBF24).withAlpha(160),
                                  width: 1.4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(180),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'DEVELOPED BY',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 2.2,
                                      color: Colors.white.withAlpha(210),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 20,
                                        height: 2,
                                        color: const Color(0xFFFBBF24),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Akram Pasha',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w900,
                                          fontStyle: FontStyle.italic,
                                          letterSpacing: 1.1,
                                          color: Color(0xFFFDE047),
                                          shadows: [
                                            Shadow(
                                              color: Color(0xFFB45309),
                                              blurRadius: 10,
                                              offset: Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 20,
                                        height: 2,
                                        color: const Color(0xFFFBBF24),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Glowing Interactive Progress Capsule
                            Container(
                              height: 18,
                              constraints: const BoxConstraints(maxWidth: 340),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: Colors.black.withAlpha(170),
                                border: Border.all(
                                  color: Colors.white.withAlpha(190),
                                  width: 1.6,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(140),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(2),
                              child: Stack(
                                children: [
                                  FractionallySizedBox(
                                    widthFactor: _progressAnim.value.clamp(0.02, 1.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFFE082),
                                            Color(0xFFFFA000),
                                            Color(0xFFFF5722),
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFFFA000).withAlpha(240),
                                            blurRadius: 8,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // Glowing cricket ball spinner at the leading edge
                                  if (_progressAnim.value < 0.98)
                                    Align(
                                      alignment: Alignment(
                                        (_progressAnim.value * 2.0) - 1.0,
                                        0.0,
                                      ),
                                      child: RotationTransition(
                                        turns: _ballSpinController,
                                        child: Container(
                                          width: 14,
                                          height: 14,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: const Color(0xFFDC2626),
                                            border: Border.all(color: Colors.white, width: 1.5),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFFFFD54F).withAlpha(255),
                                                blurRadius: 6,
                                                spreadRadius: 2,
                                              ),
                                            ],
                                          ),
                                          child: const Center(
                                            child: Text('🏏', style: TextStyle(fontSize: 8)),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // If Welcome Page is ready, show big interactive button
                            if (widget.isWelcomePage && (_isCompleted || percentInt >= 100)) ...[
                              const SizedBox(height: 14),
                              ScaleTransition(
                                scale: _enterButtonScale,
                                child: ElevatedButton(
                                  key: const Key('enter_arena_button'),
                                  onPressed: widget.onAnimationComplete,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF10B981),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                                    elevation: 6,
                                    shadowColor: const Color(0xFF10B981).withAlpha(200),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('🏏  ', style: TextStyle(fontSize: 18)),
                                      Text(
                                        widget.hasActiveMatch ? 'RESUME MATCH ➔' : 'ENTER CRICKET ARENA ➔',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (widget.hasActiveMatch && widget.onNewMatch != null) ...[
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () {
                                    widget.onNewMatch?.call();
                                    widget.onAnimationComplete();
                                  },
                                  child: const Text(
                                    '➕ Start New Match Instead',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Colors.white70,
                                    ),
                                  ),
                                ),
                              ],
                            ] else ...[
                              const SizedBox(height: 8),
                              // Loading Status Counter
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '⚡ Loading Galli Arena... $percentInt%',
                                    style: TextStyle(
                                      color: Colors.white.withAlpha(235),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      shadows: const [
                                        Shadow(
                                          color: Colors.black,
                                          blurRadius: 6,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (widget.isWelcomePage) ...[
                                    const SizedBox(width: 10),
                                    InkWell(
                                      onTap: widget.onAnimationComplete,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withAlpha(160),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Colors.white.withAlpha(120)),
                                        ),
                                        child: const Text(
                                          'Skip ➔',
                                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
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

class _InteractiveSpark {
  final Offset position;
  final DateTime createdAt;
  final String emoji;
  final Color color;

  _InteractiveSpark({
    required this.position,
    required this.createdAt,
    required this.emoji,
    required this.color,
  });
}

class _SunMote {
  double x;
  double y;
  final double radius;
  final double speed;
  final double opacity;

  _SunMote({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.opacity,
  });
}

class _SunMotePainter extends CustomPainter {
  final List<_SunMote> motes;
  final double progress;

  _SunMotePainter({required this.motes, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (var m in motes) {
      final curY = ((m.y - (m.speed * 100 * progress)) % 1.0) * size.height;
      final curX = (m.x * size.width) + sin(curY * 0.02) * 8;

      paint.color = const Color(0xFFFDE047).withAlpha((m.opacity * 255).toInt());
      canvas.drawCircle(Offset(curX, curY), m.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SunMotePainter oldDelegate) => true;
}

class _ShimmerPainter extends CustomPainter {
  final double progress;

  _ShimmerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress < -0.3 || progress > 1.3) return;

    final rect = Offset.zero & size;
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withAlpha(0),
        Colors.white.withAlpha(35),
        Colors.white.withAlpha(85),
        Colors.white.withAlpha(35),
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
  bool shouldRepaint(covariant _ShimmerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
