import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/user_settings.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../utils/unit_converter.dart';

/// Professional 240° Aviation & Alpine Altimeter Gauge with animated mountain topography and climb/descent variometer effect.
/// Strictly height-locked to match SpeedDisplay so the gauge never shifts vertically when numbers change.
class AltimeterGaugeDisplay extends StatefulWidget {
  final double? altitudeMeters;
  final double? accuracyMeters;
  final double? minAltitudeMeters;
  final double? maxAltitudeMeters;
  final double elevationGainMeters;
  final double elevationLossMeters;
  final List<double> altitudeHistoryMeters;
  final AltitudeUnit unit;
  final AppStrings strings;

  const AltimeterGaugeDisplay({
    super.key,
    required this.altitudeMeters,
    required this.accuracyMeters,
    this.minAltitudeMeters,
    this.maxAltitudeMeters,
    this.elevationGainMeters = 0.0,
    this.elevationLossMeters = 0.0,
    this.altitudeHistoryMeters = const [],
    required this.unit,
    this.strings = const AppStrings(AppLanguage.tr),
  });

  @override
  State<AltimeterGaugeDisplay> createState() => _AltimeterGaugeDisplayState();
}

class _AltimeterGaugeDisplayState extends State<AltimeterGaugeDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;
  double _verticalDeltaM = 0.0;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant AltimeterGaugeDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.altitudeMeters != null && oldWidget.altitudeMeters != null) {
      final diff = widget.altitudeMeters! - oldWidget.altitudeMeters!;
      if (diff.abs() >= 0.3) {
        _verticalDeltaM = diff;
      } else {
        _verticalDeltaM *= 0.7;
      }
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  double _computeVerticalTrendMeters() {
    final history = widget.altitudeHistoryMeters;
    if (history.length >= 3) {
      final recent = history.last;
      final older = history[math.max(0, history.length - 4)];
      final diff = recent - older;
      if (diff.abs() >= 0.5) return diff;
    }
    return _verticalDeltaM;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final s = widget.strings;

    final rawAltM = widget.altitudeMeters ?? 0.0;
    final hasReading = widget.altitudeMeters != null && !widget.altitudeMeters!.isNaN;

    final convertedAlt = hasReading
        ? UnitConverter.convertAltitude(rawAltM, widget.unit)
        : null;
    final convertedMinAlt = widget.minAltitudeMeters != null
        ? UnitConverter.convertAltitude(widget.minAltitudeMeters!, widget.unit)
        : null;
    final convertedMaxAlt = widget.maxAltitudeMeters != null
        ? UnitConverter.convertAltitude(widget.maxAltitudeMeters!, widget.unit)
        : null;
    final convertedGain = UnitConverter.convertAltitude(widget.elevationGainMeters, widget.unit);
    final convertedLoss = UnitConverter.convertAltitude(widget.elevationLossMeters, widget.unit);

    final double maxDialAlt;
    if (widget.unit == AltitudeUnit.meters) {
      final ref = math.max(convertedAlt ?? 0.0, convertedMaxAlt ?? 0.0);
      if (ref <= 1800) {
        maxDialAlt = 2000.0;
      } else if (ref <= 2800) {
        maxDialAlt = 3000.0;
      } else {
        maxDialAlt = 5000.0;
      }
    } else {
      final ref = math.max(convertedAlt ?? 0.0, convertedMaxAlt ?? 0.0);
      if (ref <= 5500) {
        maxDialAlt = 6000.0;
      } else if (ref <= 9500) {
        maxDialAlt = 10000.0;
      } else {
        maxDialAlt = 16000.0;
      }
    }

    final trendM = _computeVerticalTrendMeters();
    final isClimbing = trendM > 0.6;
    final isDescending = trendM < -0.6;

    final Color primaryAccent;
    final String trendLabel;
    if (isClimbing) {
      primaryAccent = const Color(0xFF10B981);
      trendLabel = s.climbingStatus;
    } else if (isDescending) {
      primaryAccent = const Color(0xFF38BDF8);
      trendLabel = s.descendingStatus;
    } else {
      primaryAccent = isDark ? const Color(0xFF10B981) : const Color(0xFF059669);
      trendLabel = s.levelAltitudeStatus;
    }

    final altitudeText = Formatters.formatAltitude(convertedAlt);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 240° Altimeter & Topographic Variometer Dial (Fixed 268x256 matching SpeedDisplay)
        SizedBox(
          width: 268,
          height: 256,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: (convertedAlt ?? 0.0).clamp(0.0, maxDialAlt)),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            builder: (context, animatedAlt, _) {
              return AnimatedBuilder(
                animation: _waveController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _AltimeterCockpitPainter(
                      altitude: animatedAlt,
                      minAltitude: convertedMinAlt,
                      maxAltitude: convertedMaxAlt,
                      maxDialAltitude: maxDialAlt,
                      isDark: isDark,
                      hasReading: hasReading,
                      isClimbing: isClimbing,
                      isDescending: isDescending,
                      wavePhase: _waveController.value,
                      primaryAccent: primaryAccent,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Fixed 20px Trend Status Badge
                            Container(
                              height: 20,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              alignment: Alignment.center,
                              width: 118,
                              decoration: BoxDecoration(
                                color: primaryAccent.withValues(alpha: isDark ? 0.18 : 0.12),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: primaryAccent.withValues(alpha: 0.45),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                trendLabel,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                  color: primaryAccent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              s.altitudeAslLabel,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                              ),
                            ),
                            // Fixed 72px height Giant Altitude Number container (Never shifts vertically!)
                            SizedBox(
                              width: 154,
                              height: 72,
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    altitudeText,
                                    style: TextStyle(
                                      fontSize: 70,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                      letterSpacing: -2.5,
                                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                      shadows: isDark
                                          ? [
                                              Shadow(
                                                color: primaryAccent.withValues(alpha: 0.38),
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
                            // Fixed 26px height Unit Pill
                            Container(
                              height: 26,
                              width: 76,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: primaryAccent.withValues(alpha: isDark ? 0.16 : 0.12),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: primaryAccent.withValues(alpha: 0.4),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                widget.unit.label,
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
              );
            },
          ),
        ),

        const SizedBox(height: 10),

        // Bottom Micro-Telemetry Bar — Strictly single-line fixed-height Row (never wraps!)
        SizedBox(
          height: 32,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: _buildAltitudePill(
                  isDark: isDark,
                  icon: Icons.north_east_rounded,
                  label: s.elevationGain,
                  value: '+${Formatters.formatAltitude(convertedGain)} ${widget.unit.label}',
                  accentColor: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: _buildAltitudePill(
                  isDark: isDark,
                  icon: Icons.south_east_rounded,
                  label: s.elevationLoss,
                  value: '-${Formatters.formatAltitude(convertedLoss)} ${widget.unit.label}',
                  accentColor: const Color(0xFF38BDF8),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: _buildAltitudePill(
                  isDark: isDark,
                  icon: Icons.vertical_align_top_rounded,
                  label: s.maxAlt,
                  value: '${Formatters.formatAltitude(convertedMaxAlt)} ${widget.unit.label}',
                  accentColor: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAltitudePill({
    required bool isDark,
    required IconData icon,
    required String label,
    required String value,
    required Color accentColor,
  }) {
    return Container(
      constraints: const BoxConstraints(minWidth: 94),
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B22) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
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

class _AltimeterCockpitPainter extends CustomPainter {
  final double altitude;
  final double? minAltitude;
  final double? maxAltitude;
  final double maxDialAltitude;
  final bool isDark;
  final bool hasReading;
  final bool isClimbing;
  final bool isDescending;
  final double wavePhase;
  final Color primaryAccent;

  _AltimeterCockpitPainter({
    required this.altitude,
    required this.minAltitude,
    required this.maxAltitude,
    required this.maxDialAltitude,
    required this.isDark,
    required this.hasReading,
    required this.isClimbing,
    required this.isDescending,
    required this.wavePhase,
    required this.primaryAccent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 8);
    final radius = math.min(size.width, size.height) / 2 - 14;

    const startAngle = 150.0 * math.pi / 180.0;
    const sweepAngle = 240.0 * math.pi / 180.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final clampedRatio = (altitude / maxDialAltitude).clamp(0.0, 1.0);

    // 1. Inner Topographic Mountain Silhouette & Elevation Horizon inside the dial
    final innerCircleRadius = radius - 34;
    canvas.save();
    final clipPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: innerCircleRadius));
    canvas.clipPath(clipPath);

    final mtnBaseY = center.dy + innerCircleRadius;
    final elevationLift = innerCircleRadius * (0.28 + 0.55 * clampedRatio);
    final peakY = mtnBaseY - elevationLift;
    final pulseOffset = 4.0 * math.sin(wavePhase * math.pi * 2);

    final mtnPath = Path()
      ..moveTo(center.dx - innerCircleRadius, mtnBaseY)
      ..lineTo(center.dx - innerCircleRadius * 0.55, peakY + 22 + pulseOffset)
      ..lineTo(center.dx - innerCircleRadius * 0.12, peakY + 42)
      ..lineTo(center.dx + innerCircleRadius * 0.35, peakY + pulseOffset)
      ..lineTo(center.dx + innerCircleRadius, mtnBaseY)
      ..close();

    final mtnFillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          primaryAccent.withValues(alpha: isDark ? 0.24 : 0.16),
          primaryAccent.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: innerCircleRadius));
    canvas.drawPath(mtnPath, mtnFillPaint);

    final mtnRidgePaint = Paint()
      ..color = primaryAccent.withValues(alpha: isDark ? 0.45 : 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawPath(mtnPath, mtnRidgePaint);

    for (int r = 1; r <= 3; r++) {
      final direction = isDescending ? -1.0 : 1.0;
      final phaseShift = ((wavePhase * direction + r / 3.0) % 1.0 + 1.0) % 1.0;
      final ringY = center.dy + innerCircleRadius * (0.6 - phaseShift * 1.1);
      final ringPaint = Paint()
        ..color = primaryAccent.withValues(alpha: (1.0 - phaseShift) * 0.18)
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(center.dx - innerCircleRadius * 0.7, ringY),
        Offset(center.dx + innerCircleRadius * 0.7, ringY),
        ringPaint,
      );
    }
    canvas.restore();

    // 2. Outer 240° Track Ring
    final outerBgPaint = Paint()
      ..color = isDark ? const Color(0xFF1E2631) : const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, outerBgPaint);

    // 3. Min-to-Max Recorded Altitude Span Band
    if (minAltitude != null && maxAltitude != null && maxAltitude! > minAltitude!) {
      final minR = (minAltitude! / maxDialAltitude).clamp(0.0, 1.0);
      final maxR = (maxAltitude! / maxDialAltitude).clamp(0.0, 1.0);
      final spanStart = startAngle + sweepAngle * minR;
      final spanSweep = sweepAngle * (maxR - minR);
      final spanPaint = Paint()
        ..color = const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.30 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, spanStart, spanSweep, false, spanPaint);
    }

    // 4. Active Altitude Progress Arc
    if (hasReading && clampedRatio > 0.003) {
      final activeSweep = sweepAngle * clampedRatio;

      final glowPaint = Paint()
        ..color = primaryAccent.withValues(alpha: isDark ? 0.38 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawArc(rect, startAngle, activeSweep, false, glowPaint);

      final progressPaint = Paint()
        ..shader = const SweepGradient(
          center: Alignment.center,
          startAngle: 0,
          endAngle: math.pi * 2,
          colors: [
            Color(0xFF10B981),
            Color(0xFF00E5FF),
            Color(0xFFF59E0B),
            Color(0xFF10B981),
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, activeSweep, false, progressPaint);
    }

    // 5. Precision Altitude Scale Ticks & Labels
    const totalTicks = 40;
    const majorStep = 5;
    final tickRadiusOuter = radius - 14;

    for (int i = 0; i <= totalTicks; i++) {
      final tickRatio = i / totalTicks;
      final angle = startAngle + sweepAngle * tickRatio;
      final isMajor = i % majorStep == 0;
      final isPassed = hasReading && tickRatio <= clampedRatio;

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
        final labelValue = (maxDialAltitude * tickRatio).round();
        final labelText = labelValue >= 1000 && labelValue % 100 == 0
            ? '${(labelValue / 1000).toStringAsFixed(labelValue % 1000 == 0 ? 0 : 1)}k'
            : '$labelValue';

        final textSpan = TextSpan(
          text: labelText,
          style: TextStyle(
            fontSize: 9.5,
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

    // 6. Peak Altitude Marker Dot
    if (maxAltitude != null && maxAltitude! > 0) {
      final maxRatio = (maxAltitude! / maxDialAltitude).clamp(0.0, 1.0);
      final maxAngle = startAngle + sweepAngle * maxRatio;
      final markerPos = Offset(
        center.dx + radius * math.cos(maxAngle),
        center.dy + radius * math.sin(maxAngle),
      );
      final markerPaint = Paint()
        ..color = const Color(0xFFF59E0B)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(markerPos, 4.5, markerPaint);
    }

    // 7. Glowing Tip Indicator Dot
    final tipAngle = startAngle + sweepAngle * (hasReading ? clampedRatio : 0.0);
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
  bool shouldRepaint(covariant _AltimeterCockpitPainter oldDelegate) {
    return oldDelegate.altitude != altitude ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.minAltitude != minAltitude ||
        oldDelegate.maxAltitude != maxAltitude ||
        oldDelegate.isDark != isDark ||
        oldDelegate.primaryAccent != primaryAccent;
  }
}
