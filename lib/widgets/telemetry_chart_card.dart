import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/app_strings.dart';
import '../utils/unit_converter.dart';

/// Dual-series glowing telemetry sparkline card showing recent speed and altitude history.
class TelemetryChartCard extends StatelessWidget {
  final List<double> speedHistoryMs;
  final List<double> altitudeHistoryM;
  final SpeedUnit speedUnit;
  final AltitudeUnit altitudeUnit;
  final AppStrings strings;

  const TelemetryChartCard({
    super.key,
    required this.speedHistoryMs,
    required this.altitudeHistoryM,
    required this.speedUnit,
    required this.altitudeUnit,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final convertedSpeeds = speedHistoryMs
        .map((s) => UnitConverter.convertSpeed(s, speedUnit))
        .toList();
    final convertedAlts = altitudeHistoryM
        .map((a) => UnitConverter.convertAltitude(a, altitudeUnit))
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B22) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.show_chart_rounded,
                    size: 16,
                    color: Color(0xFF00E5FF),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    strings.telemetryChartTitle,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildLegendDot(const Color(0xFF00E5FF), '${strings.speedSeries} (${speedUnit.label})'),
                  const SizedBox(width: 12),
                  _buildLegendDot(const Color(0xFF10B981), '${strings.altitudeSeries} (${altitudeUnit.label})'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 64,
            width: double.infinity,
            child: CustomPaint(
              painter: _TelemetrySparklinePainter(
                speeds: convertedSpeeds,
                altitudes: convertedAlts,
                isDark: isDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }
}

class _TelemetrySparklinePainter extends CustomPainter {
  final List<double> speeds;
  final List<double> altitudes;
  final bool isDark;

  _TelemetrySparklinePainter({
    required this.speeds,
    required this.altitudes,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.black.withValues(alpha: 0.05)
      ..strokeWidth = 1;

    for (int i = 0; i <= 2; i++) {
      final y = size.height * (i / 2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (altitudes.length >= 2) {
      _drawSeries(
        canvas: canvas,
        size: size,
        values: altitudes,
        lineColor: const Color(0xFF10B981),
        fillAlpha: 0.14,
      );
    }

    if (speeds.length >= 2) {
      _drawSeries(
        canvas: canvas,
        size: size,
        values: speeds,
        lineColor: const Color(0xFF00E5FF),
        fillAlpha: 0.20,
      );
    } else {
      // Idle baseline wave preview
      final idlePaint = Paint()
        ..color = const Color(0xFF00E5FF).withValues(alpha: 0.25)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      final path = Path()
        ..moveTo(0, size.height - 6)
        ..lineTo(size.width, size.height - 6);
      canvas.drawPath(path, idlePaint);
    }
  }

  void _drawSeries({
    required Canvas canvas,
    required Size size,
    required List<double> values,
    required Color lineColor,
    required double fillAlpha,
  }) {
    double minVal = values.reduce(math.min);
    double maxVal = values.reduce(math.max);
    if ((maxVal - minVal).abs() < 1.0) {
      minVal -= 5.0;
      maxVal += 5.0;
    }

    final linePath = Path();
    final fillPath = Path();

    for (int i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final norm = ((values[i] - minVal) / (maxVal - minVal)).clamp(0.0, 1.0);
      final y = size.height - (norm * (size.height - 10)) - 5;

      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: fillAlpha),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _TelemetrySparklinePainter oldDelegate) {
    return oldDelegate.speeds != speeds ||
        oldDelegate.altitudes != altitudes ||
        oldDelegate.isDark != isDark;
  }
}
