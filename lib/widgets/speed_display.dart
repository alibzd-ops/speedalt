import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/user_settings.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../utils/unit_converter.dart';

/// Premium automotive cockpit speedometer supporting both 240° Radial Dial and Futuristic Digital HUD.
/// Layout geometry is strictly height-locked so the dial never shifts vertically when digits or warnings change.
class SpeedDisplay extends StatelessWidget {
  final double currentSpeedMs;
  final double maxSpeedMs;
  final SpeedUnit unit;
  final bool isTracking;
  final double? heading;
  final double accelerationMs2;
  final double? speedLimitInUnit;
  final GaugeStyle gaugeStyle;
  final AppStrings strings;

  const SpeedDisplay({
    super.key,
    required this.currentSpeedMs,
    required this.unit,
    required this.isTracking,
    this.maxSpeedMs = 0.0,
    this.heading,
    this.accelerationMs2 = 0.0,
    this.speedLimitInUnit,
    this.gaugeStyle = GaugeStyle.analogCockpit,
    this.strings = const AppStrings(AppLanguage.tr),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final convertedSpeed = UnitConverter.convertSpeed(currentSpeedMs, unit);
    final convertedMaxSpeed = UnitConverter.convertSpeed(maxSpeedMs, unit);
    final speedText = Formatters.formatSpeed(convertedSpeed);
    final maxDialSpeed = unit == SpeedUnit.kmh ? 240.0 : 160.0;

    final isOverLimit = speedLimitInUnit != null &&
        speedLimitInUnit! > 0 &&
        convertedSpeed > speedLimitInUnit!;

    final primaryAccent = isOverLimit
        ? const Color(0xFFFF3B5C)
        : (isDark ? const Color(0xFF00E5FF) : const Color(0xFF0284C7));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Main Gauge (Fixed 256px height box so dial center never moves)
        SizedBox(
          height: 256,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              if (gaugeStyle == GaugeStyle.analogCockpit)
                _buildAnalogCockpit(
                  context: context,
                  isDark: isDark,
                  convertedSpeed: convertedSpeed,
                  convertedMaxSpeed: convertedMaxSpeed,
                  maxDialSpeed: maxDialSpeed,
                  speedText: speedText,
                  primaryAccent: primaryAccent,
                  isOverLimit: isOverLimit,
                )
              else
                Center(
                  child: _buildDigitalCockpit(
                    context: context,
                    isDark: isDark,
                    convertedSpeed: convertedSpeed,
                    convertedMaxSpeed: convertedMaxSpeed,
                    maxDialSpeed: maxDialSpeed,
                    speedText: speedText,
                    primaryAccent: primaryAccent,
                    isOverLimit: isOverLimit,
                  ),
                ),

              // Overlaid Speed Limit Warning Pill at bottom opening of the 240° dial (Zero layout shift!)
              if (isOverLimit)
                Positioned(
                  bottom: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF1E42), Color(0xFFFF6B00)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF1E42).withValues(alpha: 0.45),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 14),
                        const SizedBox(width: 5),
                        Text(
                          '${strings.speedLimitExceeded} (${speedLimitInUnit!.round()} ${unit.label})',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Bottom Telemetry Micro-Bar — Strictly single-line fixed-height Row (never wraps to 2 lines!)
        SizedBox(
          height: 32,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: _buildTelemetryPill(
                  isDark: isDark,
                  icon: Icons.explore_rounded,
                  label: strings.compassLabel,
                  value: strings.formatHeadingCardinal(heading),
                  accentColor: const Color(0xFF38BDF8),
                  minWidth: 96,
                ),
              ),
              if (speedLimitInUnit != null && speedLimitInUnit! > 0) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: _buildTelemetryPill(
                    isDark: isDark,
                    icon: Icons.speed_rounded,
                    label: strings.speedLimitLabel,
                    value: '${speedLimitInUnit!.round()} ${unit.label}',
                    accentColor: isOverLimit ? const Color(0xFFFF3B5C) : const Color(0xFFF59E0B),
                    highlight: isOverLimit,
                    minWidth: 102,
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Flexible(
                child: _buildTelemetryPill(
                  isDark: isDark,
                  icon: Icons.bolt_rounded,
                  label: strings.gForceLabel,
                  value: '${(accelerationMs2 / 9.81).abs().toStringAsFixed(2)} G',
                  accentColor: const Color(0xFF10B981),
                  minWidth: 94,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnalogCockpit({
    required BuildContext context,
    required bool isDark,
    required double convertedSpeed,
    required double convertedMaxSpeed,
    required double maxDialSpeed,
    required String speedText,
    required Color primaryAccent,
    required bool isOverLimit,
  }) {
    return SizedBox(
      width: 268,
      height: 256,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: convertedSpeed),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        builder: (context, animatedSpeed, child) {
          return CustomPaint(
            painter: _CockpitGaugePainter(
              speed: animatedSpeed,
              maxRecordedSpeed: convertedMaxSpeed,
              speedLimit: speedLimitInUnit,
              maxDialSpeed: maxDialSpeed,
              isDark: isDark,
              isTracking: isTracking,
              primaryAccent: primaryAccent,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Fixed 16px height Status Row
                    SizedBox(
                      height: 16,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isTracking
                                  ? const Color(0xFF10B981)
                                  : (isDark ? Colors.white38 : Colors.grey),
                              boxShadow: isTracking
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF10B981).withValues(alpha: 0.7),
                                        blurRadius: 8,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            strings.currentSpeedLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.6,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Fixed 80px height Giant Speed Number container (Never shifts vertically for 1, 2, or 3 digits!)
                    SizedBox(
                      width: 154,
                      height: 80,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            speedText,
                            style: TextStyle(
                              fontSize: 80,
                              fontWeight: FontWeight.w900,
                              height: 1.0,
                              letterSpacing: -3.0,
                              color: isOverLimit
                                  ? const Color(0xFFFF3B5C)
                                  : (isDark ? Colors.white : const Color(0xFF0F172A)),
                              fontFeatures: const [FontFeature.tabularFigures()],
                              shadows: isDark
                                  ? [
                                      Shadow(
                                        color: primaryAccent.withValues(alpha: 0.35),
                                        blurRadius: 20,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Fixed 26px height Unit Badge
                    Container(
                      height: 26,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      width: 76,
                      decoration: BoxDecoration(
                        color: primaryAccent.withValues(alpha: isDark ? 0.16 : 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: primaryAccent.withValues(alpha: 0.4),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        unit.label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: primaryAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDigitalCockpit({
    required BuildContext context,
    required bool isDark,
    required double convertedSpeed,
    required double convertedMaxSpeed,
    required double maxDialSpeed,
    required String speedText,
    required Color primaryAccent,
    required bool isOverLimit,
  }) {
    final progress = (convertedSpeed / maxDialSpeed).clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      height: 230,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF161B22), const Color(0xFF0D1117)]
              : [Colors.white, const Color(0xFFF1F5F9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: primaryAccent.withValues(alpha: isDark ? 0.35 : 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryAccent.withValues(alpha: isDark ? 0.14 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            strings.currentSpeedLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.0,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 102,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    speedText,
                    style: TextStyle(
                      fontSize: 98,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                      letterSpacing: -4,
                      color: primaryAccent,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: primaryAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    unit.label,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: primaryAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: isDark ? Colors.white10 : Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(primaryAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryPill({
    required bool isDark,
    required IconData icon,
    required String label,
    required String value,
    required Color accentColor,
    bool highlight = false,
    double minWidth = 92,
  }) {
    return Container(
      constraints: BoxConstraints(minWidth: minWidth),
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: highlight
            ? accentColor.withValues(alpha: 0.18)
            : (isDark ? const Color(0xFF161B22) : Colors.white),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight
              ? accentColor
              : (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 13, color: accentColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '$label: $value',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CockpitGaugePainter extends CustomPainter {
  final double speed;
  final double maxRecordedSpeed;
  final double? speedLimit;
  final double maxDialSpeed;
  final bool isDark;
  final bool isTracking;
  final Color primaryAccent;

  _CockpitGaugePainter({
    required this.speed,
    required this.maxRecordedSpeed,
    required this.speedLimit,
    required this.maxDialSpeed,
    required this.isDark,
    required this.isTracking,
    required this.primaryAccent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 8);
    final radius = math.min(size.width, size.height) / 2 - 14;

    const startAngle = 150.0 * math.pi / 180.0;
    const sweepAngle = 240.0 * math.pi / 180.0;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // 1. Subtle outer glow ring
    final outerBgPaint = Paint()
      ..color = isDark ? const Color(0xFF1E2631) : const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, outerBgPaint);

    // 2. Speed Limit Redline zone on outer track if speedLimit is enabled
    if (speedLimit != null && speedLimit! > 0 && speedLimit! < maxDialSpeed) {
      final limitRatio = (speedLimit! / maxDialSpeed).clamp(0.0, 1.0);
      final limitStartAngle = startAngle + sweepAngle * limitRatio;
      final limitSweepAngle = sweepAngle * (1.0 - limitRatio);

      final redlinePaint = Paint()
        ..color = const Color(0xFFFF3B5C).withValues(alpha: isDark ? 0.28 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, limitStartAngle, limitSweepAngle, false, redlinePaint);
    }

    // 3. Active Speed Progress Arc with gradient
    final clampedRatio = (speed / maxDialSpeed).clamp(0.0, 1.0);
    if (clampedRatio > 0.003) {
      final activeSweep = sweepAngle * clampedRatio;

      final glowPaint = Paint()
        ..color = primaryAccent.withValues(alpha: isDark ? 0.35 : 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawArc(rect, startAngle, activeSweep, false, glowPaint);

      final progressPaint = Paint()
        ..shader = SweepGradient(
          center: Alignment.center,
          startAngle: 0,
          endAngle: math.pi * 2,
          colors: [
            const Color(0xFF00E5FF),
            const Color(0xFF10B981),
            primaryAccent,
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, activeSweep, false, progressPaint);
    }

    // 4. Precision Tick Marks & Numbers
    const totalTicks = 48;
    const majorStep = 4; // 12 major ticks
    final tickRadiusOuter = radius - 14;

    for (int i = 0; i <= totalTicks; i++) {
      final tickRatio = i / totalTicks;
      final angle = startAngle + sweepAngle * tickRatio;
      final isMajor = i % majorStep == 0;
      final isPassed = tickRatio <= clampedRatio && speed > 0;

      final tickLength = isMajor ? 11.0 : 5.5;
      final p1 = Offset(
        center.dx + (tickRadiusOuter - tickLength) * math.cos(angle),
        center.dy + (tickRadiusOuter - tickLength) * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + tickRadiusOuter * math.cos(angle),
        center.dy + tickRadiusOuter * math.sin(angle),
      );

      final tickPaint = Paint()
        ..color = isPassed
            ? primaryAccent
            : (isDark
                ? Colors.white.withValues(alpha: isMajor ? 0.55 : 0.22)
                : Colors.black.withValues(alpha: isMajor ? 0.45 : 0.18))
        ..strokeWidth = isMajor ? 2.2 : 1.2
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(p1, p2, tickPaint);

      if (isMajor) {
        final labelValue = (maxDialSpeed * tickRatio).round();
        final textSpan = TextSpan(
          text: '$labelValue',
          style: TextStyle(
            fontSize: 10,
            fontWeight: isPassed ? FontWeight.w800 : FontWeight.w600,
            color: isPassed
                ? primaryAccent
                : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
          ),
        );
        final tp = TextPainter(
          text: textSpan,
          textDirection: TextDirection.ltr,
        )..layout();

        final labelRadius = tickRadiusOuter - 23;
        final labelPos = Offset(
          center.dx + labelRadius * math.cos(angle) - tp.width / 2,
          center.dy + labelRadius * math.sin(angle) - tp.height / 2,
        );
        tp.paint(canvas, labelPos);
      }
    }

    // 5. Peak Speed Marker
    if (maxRecordedSpeed > 1.0) {
      final maxRatio = (maxRecordedSpeed / maxDialSpeed).clamp(0.0, 1.0);
      final maxAngle = startAngle + sweepAngle * maxRatio;
      final markerPos = Offset(
        center.dx + radius * math.cos(maxAngle),
        center.dy + radius * math.sin(maxAngle),
      );
      final markerPaint = Paint()
        ..color = Colors.deepOrangeAccent
        ..style = PaintingStyle.fill;
      canvas.drawCircle(markerPos, 4.5, markerPaint);
    }

    // 6. Glowing Tip Indicator Dot
    final tipAngle = startAngle + sweepAngle * clampedRatio;
    final tipCenter = Offset(
      center.dx + radius * math.cos(tipAngle),
      center.dy + radius * math.sin(tipAngle),
    );
    final tipOuterPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final tipBorderPaint = Paint()
      ..color = primaryAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawCircle(tipCenter, 6.5, tipOuterPaint);
    canvas.drawCircle(tipCenter, 6.5, tipBorderPaint);
  }

  @override
  bool shouldRepaint(covariant _CockpitGaugePainter oldDelegate) {
    return oldDelegate.speed != speed ||
        oldDelegate.maxRecordedSpeed != maxRecordedSpeed ||
        oldDelegate.speedLimit != speedLimit ||
        oldDelegate.isDark != isDark ||
        oldDelegate.primaryAccent != primaryAccent;
  }
}
