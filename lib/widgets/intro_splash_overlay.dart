import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user_settings.dart';
import '../utils/app_strings.dart';

/// Bricks-Breaker-style full-screen opening intro sequence with:
/// 1. 3D Topographic Horizon & Satellite Radar Lock buildup
/// 2. Full 240° Automotive Cockpit Needle Sweep ("Kadran Selamlama" 0 -> 240 -> 0)
/// 3. Elastic Hero Logo & Ribbon Reveal ("BZD STUDIO • HIZ ÖLÇER: MESAFE VE RAKIM")
/// 4. Seamless Glide & Fade Transition + "Geçmek için dokun ➔" skip action.
class IntroSplashOverlay extends StatefulWidget {
  final Widget child;
  final AppStrings strings;

  const IntroSplashOverlay({
    super.key,
    required this.child,
    this.strings = const AppStrings(AppLanguage.tr),
  });

  static void replay(BuildContext context) {
    final state = context.findAncestorStateOfType<_IntroSplashOverlayState>();
    state?.replayIntro();
  }

  @override
  State<IntroSplashOverlay> createState() => _IntroSplashOverlayState();
}

class _IntroSplashOverlayState extends State<IntroSplashOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isDismissed = false;
  bool _isFadingOut = false;
  Timer? _autoFinishTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    _startSequence();
  }

  void _startSequence() {
    _autoFinishTimer?.cancel();
    _controller.forward(from: 0.0);
    HapticFeedback.lightImpact();
    _autoFinishTimer = Timer(const Duration(milliseconds: 3350), () {
      _finishIntro();
    });
  }

  void replayIntro() {
    setState(() {
      _isDismissed = false;
      _isFadingOut = false;
    });
    _startSequence();
  }

  void _finishIntro() {
    if (_isFadingOut || _isDismissed || !mounted) return;
    setState(() {
      _isFadingOut = true;
    });
    _autoFinishTimer?.cancel();
    Future.delayed(const Duration(milliseconds: 420), () {
      if (mounted) {
        setState(() {
          _isDismissed = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _autoFinishTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDismissed) {
      return widget.child;
    }

    final s = widget.strings;

    return Stack(
      children: [
        // Underlying live app (warming up GPS & layout seamlessly)
        widget.child,

        // Full-Screen Intro Cinema Overlay
        Positioned.fill(
          child: AnimatedOpacity(
            opacity: _isFadingOut ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOutCubic,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _finishIntro,
              child: Material(
                color: const Color(0xFF070C16),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final t = _controller.value;

                    // Phase 1 (0.0 -> 0.55): Cockpit Needle Self-Test Sweep (0 -> 240 -> 145)
                    double sweepProgress;
                    if (t < 0.32) {
                      sweepProgress = Curves.easeOutCubic.transform((t / 0.32).clamp(0.0, 1.0));
                    } else if (t < 0.52) {
                      final back = ((t - 0.32) / 0.20).clamp(0.0, 1.0);
                      sweepProgress = 1.0 - 0.38 * Curves.easeInOut.transform(back);
                    } else {
                      sweepProgress = 0.62 + 0.06 * math.sin((t - 0.52) * 14.0);
                    }

                    // Phase 2 (0.28 -> 0.72): Hero Brand Title & Ribbon Pop-in (Bricks Breaker style)
                    final logoProgress = Curves.elasticOut.transform(
                      ((t - 0.25) / 0.45).clamp(0.0, 1.0),
                    );
                    final logoOpacity = Curves.easeOut.transform(
                      ((t - 0.24) / 0.18).clamp(0.0, 1.0),
                    );

                    // Phase 3 (0.78 -> 1.0): Seamless upward glide right before dissolve
                    final glideUp = Curves.easeInCubic.transform(
                      ((t - 0.80) / 0.20).clamp(0.0, 1.0),
                    );

                    final displayKmh = (240 * sweepProgress).round();
                    final displayAltM = (2400 * sweepProgress).round();

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        // 1. Dynamic 3D Perspective Grid, Glowing Stars & Rising Mountain Peaks
                        CustomPaint(
                          painter: _IntroBackdropPainter(
                            progress: t,
                            sweepProgress: sweepProgress,
                          ),
                        ),

                        // 2. Center Choreographed Gauge + Hero Brand Reveal
                        Transform.translate(
                          offset: Offset(0, -36.0 * glideUp),
                          child: SafeArea(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Studio Eyebrow Badge
                                Opacity(
                                  opacity: (t * 3.0).clamp(0.0, 1.0),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF00E5FF).withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: const Color(0xFF00E5FF).withValues(alpha: 0.45),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.auto_awesome_rounded, color: Color(0xFF00E5FF), size: 14),
                                        SizedBox(width: 6),
                                        Text(
                                          'BZD STUDIO',
                                          style: TextStyle(
                                            color: Color(0xFF00E5FF),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 2.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 18),

                                // Animated 240° Dual Speed + Altitude Self-Test Crest
                                SizedBox(
                                  width: 248,
                                  height: 236,
                                  child: CustomPaint(
                                    painter: _IntroCrestGaugePainter(
                                      sweepProgress: sweepProgress,
                                      timeline: t,
                                    ),
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 18),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 140,
                                              height: 64,
                                              child: Center(
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    '$displayKmh',
                                                    style: const TextStyle(
                                                      fontSize: 64,
                                                      fontWeight: FontWeight.w900,
                                                      height: 1.0,
                                                      letterSpacing: -2.5,
                                                      color: Colors.white,
                                                      fontFeatures: [FontFeature.tabularFigures()],
                                                      shadows: [
                                                        Shadow(
                                                          color: Color(0x9900E5FF),
                                                          blurRadius: 24,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const Text(
                                              'km/h',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF00E5FF),
                                                letterSpacing: 1.2,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              width: 96,
                                              height: 24,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF10B981).withValues(alpha: 0.18),
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: const Color(0xFF10B981).withValues(alpha: 0.5),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  const Icon(
                                                    Icons.terrain_rounded,
                                                    size: 13,
                                                    color: Color(0xFF10B981),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    '▲ $displayAltM m',
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w900,
                                                      color: Color(0xFF10B981),
                                                      fontFeatures: [FontFeature.tabularFigures()],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 12),

                                // Bricks-Breaker-Style Hero Title & Gold Ribbon Pop-In
                                Opacity(
                                  opacity: logoOpacity,
                                  child: Transform.scale(
                                    scale: 0.65 + 0.35 * logoProgress,
                                    child: Column(
                                      children: [
                                        ShaderMask(
                                          shaderCallback: (bounds) => const LinearGradient(
                                            colors: [
                                              Color(0xFFFFFFFF),
                                              Color(0xFF7DD3FC),
                                              Color(0xFF00E5FF),
                                            ],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          ).createShader(bounds),
                                          child: const Text(
                                            'HIZ ÖLÇER',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 42,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1.5,
                                              height: 1.0,
                                              color: Colors.white,
                                              shadows: [
                                                Shadow(
                                                  color: Color(0x8800E5FF),
                                                  blurRadius: 24,
                                                  offset: Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        // Gold/Emerald Emblem Ribbon ("MESAFE VE RAKIM")
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFFFFB800),
                                                Color(0xFFFF7A00),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(20),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFFFF9900).withValues(alpha: 0.45),
                                                blurRadius: 16,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: Text(
                                            s.introSubtitleRibbon,
                                            style: const TextStyle(
                                              color: Color(0xFF0F172A),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 2.0,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // Telemetry Boot Progress Bar
                                SizedBox(
                                  width: 210,
                                  child: Column(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: (t / 0.88).clamp(0.0, 1.0),
                                          minHeight: 5,
                                          backgroundColor: Colors.white12,
                                          valueColor: const AlwaysStoppedAnimation<Color>(
                                            Color(0xFF00E5FF),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        s.introTelemetryBoot,
                                        style: const TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // 3. Bottom "Geçmek için dokun ➔" Skip Hint Pill (Identical to Bricks Breaker)
                        Positioned(
                          bottom: 28,
                          right: 24,
                          child: SafeArea(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Text(
                                s.introSkipHint,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _IntroBackdropPainter extends CustomPainter {
  final double progress;
  final double sweepProgress;

  _IntroBackdropPainter({
    required this.progress,
    required this.sweepProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Deep cockpit sky & horizon radial glow
    final bgPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.15),
        radius: 0.85,
        colors: [
          const Color(0xFF0D2840).withValues(alpha: 0.85),
          const Color(0xFF070C16),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Rising Topographic Mountain Range Silhouette at the bottom
    final mtnLift = Curves.easeOutCubic.transform((progress * 1.6).clamp(0.0, 1.0));
    final baseY = size.height;
    final mtnHeight = size.height * 0.26 * mtnLift;

    final mtnPath = Path()
      ..moveTo(0, baseY)
      ..lineTo(0, baseY - mtnHeight * 0.45)
      ..lineTo(size.width * 0.25, baseY - mtnHeight * 0.88)
      ..lineTo(size.width * 0.48, baseY - mtnHeight * 0.52)
      ..lineTo(size.width * 0.74, baseY - mtnHeight * 1.05)
      ..lineTo(size.width, baseY - mtnHeight * 0.55)
      ..lineTo(size.width, baseY)
      ..close();

    final mtnPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.22),
          const Color(0xFF00E5FF).withValues(alpha: 0.03),
        ],
      ).createShader(rect);
    canvas.drawPath(mtnPath, mtnPaint);

    final ridgePaint = Paint()
      ..color = const Color(0xFF10B981).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(mtnPath, ridgePaint);
  }

  @override
  bool shouldRepaint(covariant _IntroBackdropPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.sweepProgress != sweepProgress;
  }
}

class _IntroCrestGaugePainter extends CustomPainter {
  final double sweepProgress;
  final double timeline;

  _IntroCrestGaugePainter({
    required this.sweepProgress,
    required this.timeline,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 8);
    final radius = math.min(size.width, size.height) / 2 - 14;

    const startAngle = 150.0 * math.pi / 180.0;
    const sweepAngle = 240.0 * math.pi / 180.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Outer Track
    final trackPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, trackPaint);

    // Active Neon Sweep Arc
    final activeSweep = sweepAngle * sweepProgress.clamp(0.02, 1.0);
    final glowPaint = Paint()
      ..color = const Color(0xFF00E5FF).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawArc(rect, startAngle, activeSweep, false, glowPaint);

    final arcPaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          Color(0xFF00E5FF),
          Color(0xFF10B981),
          Color(0xFFFFB800),
          Color(0xFFFF3B5C),
          Color(0xFF00E5FF),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, activeSweep, false, arcPaint);

    // Inner Altimeter Emerald Ring
    final innerRect = Rect.fromCircle(center: center, radius: radius - 20);
    final innerTrackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(innerRect, startAngle, sweepAngle, false, innerTrackPaint);

    final innerActivePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(innerRect, startAngle, activeSweep * 0.92, false, innerActivePaint);

    // Glowing Needle Tip Dot
    final tipAngle = startAngle + activeSweep;
    final tipPos = Offset(
      center.dx + radius * math.cos(tipAngle),
      center.dy + radius * math.sin(tipAngle),
    );
    canvas.drawCircle(tipPos, 7, Paint()..color = Colors.white);
    canvas.drawCircle(
      tipPos,
      7,
      Paint()
        ..color = const Color(0xFFFFB800)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
  }

  @override
  bool shouldRepaint(covariant _IntroCrestGaugePainter oldDelegate) {
    return oldDelegate.sweepProgress != sweepProgress ||
        oldDelegate.timeline != timeline;
  }
}
