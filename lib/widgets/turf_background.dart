import 'package:flutter/material.dart';
import '../theme/colors.dart';

class TurfBackgroundWidget extends StatelessWidget {
  final double height;
  final Widget? child;

  const TurfBackgroundWidget({
    super.key,
    this.height = 240,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppThemeController.instance,
      builder: (context, _) {
        final isDark = AppThemeController.instance.isDark;

        return SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            children: [
              // Dynamic Stadium Canvas (Dark Neon or Sunny Daytime)
              CustomPaint(
                size: Size(double.infinity, height),
                painter: isDark ? _StadiumNeonPainter() : _DaytimeTurfPainter(),
              ),

              // Ambient decorative cricket floating symbols
              Positioned(
                bottom: 25,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildFloatIcon('🏏', 20, isDark),
                    _buildFloatIcon('✨', 18, isDark),
                    _buildFloatIcon('⚡', 18, isDark),
                    _buildFloatIcon('👑', 20, isDark),
                    _buildFloatIcon('⭐', 18, isDark),
                  ],
                ),
              ),

              if (child != null) Positioned.fill(child: child!),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFloatIcon(String emoji, double size, bool isDark) {
    return Opacity(
      opacity: isDark ? 0.18 : 0.28,
      child: Text(
        emoji,
        style: TextStyle(fontSize: size),
      ),
    );
  }
}

class _StadiumNeonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Deep midnight stadium gradient background
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0F1028),
          Color(0xFF0C0E1B),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Dual Neon Floodlight Beams (Left Violet, Right Cyan)
    final leftGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.8, -0.9),
        radius: 1.1,
        colors: [
          const Color(0xFF8B5CF6).withAlpha(90),
          const Color(0xFF7C3AED).withAlpha(40),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), leftGlow);

    final rightGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.8, -0.9),
        radius: 1.1,
        colors: [
          const Color(0xFF06B6D4).withAlpha(70),
          const Color(0xFF3B82F6).withAlpha(30),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), rightGlow);

    // 3. Subtle pitch horizon line at bottom
    final pitchPaint = Paint()
      ..color = const Color(0xFF10B981).withAlpha(40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(0, size.height - 2),
      Offset(size.width, size.height - 2),
      pitchPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DaytimeTurfPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Crisp daytime arena gradient
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFE2E8F0),
          Color(0xFFF1F5F9),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Warm sunlight flare from top center
    final sunGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -1.0),
        radius: 1.2,
        colors: [
          const Color(0xFFFDE68A).withAlpha(120),
          const Color(0xFFBAE6FD).withAlpha(60),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), sunGlow);

    // 3. Crisp grass boundary turf line at bottom
    final pitchPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawLine(
      Offset(0, size.height - 2),
      Offset(size.width, size.height - 2),
      pitchPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
