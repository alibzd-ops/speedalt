import 'package:flutter/material.dart';
import '../models/user_settings.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../utils/unit_converter.dart';

/// Premium Altimeter widget displaying current altitude, vertical accuracy, min/max altitude, and ascent/descent.
class AltitudeDisplay extends StatelessWidget {
  final double? altitudeMeters;
  final double? accuracyMeters;
  final AltitudeUnit unit;
  final double? minAltitudeMeters;
  final double? maxAltitudeMeters;
  final double elevationGainMeters;
  final double elevationLossMeters;
  final AppStrings? strings;

  const AltitudeDisplay({
    super.key,
    required this.altitudeMeters,
    required this.accuracyMeters,
    required this.unit,
    this.minAltitudeMeters,
    this.maxAltitudeMeters,
    this.elevationGainMeters = 0.0,
    this.elevationLossMeters = 0.0,
    this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final s = strings;

    final convertedAltitude = altitudeMeters != null
        ? UnitConverter.convertAltitude(altitudeMeters!, unit)
        : null;
    final altitudeText = Formatters.formatAltitude(convertedAltitude);

    final convertedMaxAlt = maxAltitudeMeters != null
        ? Formatters.formatAltitude(UnitConverter.convertAltitude(maxAltitudeMeters!, unit))
        : '--';
    final convertedGain = Formatters.formatAltitude(
      UnitConverter.convertAltitude(elevationGainMeters, unit),
    );
    final convertedLoss = Formatters.formatAltitude(
      UnitConverter.convertAltitude(elevationLossMeters, unit),
    );

    final isAccuracyPoor = accuracyMeters != null && accuracyMeters! > 25.0;
    final accentGreen = isDark ? const Color(0xFF10B981) : const Color(0xFF059669);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B22) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? accentGreen.withValues(alpha: 0.25)
              : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: accentGreen.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Main Altitude Value
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accentGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.terrain_rounded,
                  size: 24,
                  color: accentGreen,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s != null ? s.altitudeTitle : 'Altitude',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                      letterSpacing: 0.3,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        altitudeText,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                          letterSpacing: -0.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        unit.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: accentGreen,
                        ),
                      ),
                      if (isAccuracyPoor) ...[
                        const SizedBox(width: 8),
                        Tooltip(
                          message: (s ?? const AppStrings(AppLanguage.tr)).lowPrecisionTooltip,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.info_outline_rounded, size: 12, color: Colors.amber),
                                const SizedBox(width: 4),
                                Text(
                                  s != null ? s.lowPrecision : 'Low precision',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.amber,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Right: Ascent / Descent / Peak Mini Readouts
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMiniVerticalStat(
                isDark: isDark,
                icon: Icons.north_east_rounded,
                color: const Color(0xFF10B981),
                label: (s ?? const AppStrings(AppLanguage.tr)).elevationGain,
                value: '+$convertedGain ${unit.label}',
              ),
              const SizedBox(width: 10),
              _buildMiniVerticalStat(
                isDark: isDark,
                icon: Icons.south_east_rounded,
                color: const Color(0xFF38BDF8),
                label: (s ?? const AppStrings(AppLanguage.tr)).elevationLoss,
                value: '-$convertedLoss ${unit.label}',
              ),
              const SizedBox(width: 10),
              _buildMiniVerticalStat(
                isDark: isDark,
                icon: Icons.vertical_align_top_rounded,
                color: const Color(0xFFF59E0B),
                label: (s ?? const AppStrings(AppLanguage.tr)).maxAlt,
                value: '$convertedMaxAlt ${unit.label}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniVerticalStat({
    required bool isDark,
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
