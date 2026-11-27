import 'package:flutter/material.dart';
import '../models/user_settings.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../utils/unit_converter.dart';

/// Premium Altimeter widget with fixed-geometry 2-tier layout so long numbers or accuracy badges never shift or overflow on narrow screens.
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
    final fallbackStrings = s ?? const AppStrings(AppLanguage.tr);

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top Tier: Fixed 42px height — Icon + Title on Left, Tabular Altitude Value on Right
          SizedBox(
            height: 42,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: accentGreen.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.terrain_rounded,
                          size: 22,
                          color: accentGreen,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          s != null ? s.altitudeTitle : 'Altitude',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      if (isAccuracyPoor) ...[
                        const SizedBox(width: 6),
                        Tooltip(
                          message: fallbackStrings.lowPrecisionTooltip,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              s != null ? s.lowPrecision : 'Low precision',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.amber,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      altitudeText,
                      style: TextStyle(
                        fontSize: 26,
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
                        fontWeight: FontWeight.w800,
                        color: accentGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 16, thickness: 0.5),

          // Bottom Tier: Fixed 40px height — 3 Equal-Width Expanded Columns (Tırmanış | İniş | Maks)
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Expanded(
                  child: _buildMiniVerticalStat(
                    isDark: isDark,
                    icon: Icons.north_east_rounded,
                    color: const Color(0xFF10B981),
                    label: fallbackStrings.elevationGain,
                    value: '+$convertedGain ${unit.label}',
                    alignment: CrossAxisAlignment.start,
                  ),
                ),
                Expanded(
                  child: _buildMiniVerticalStat(
                    isDark: isDark,
                    icon: Icons.south_east_rounded,
                    color: const Color(0xFF38BDF8),
                    label: fallbackStrings.elevationLoss,
                    value: '-$convertedLoss ${unit.label}',
                    alignment: CrossAxisAlignment.center,
                  ),
                ),
                Expanded(
                  child: _buildMiniVerticalStat(
                    isDark: isDark,
                    icon: Icons.vertical_align_top_rounded,
                    color: const Color(0xFFF59E0B),
                    label: fallbackStrings.maxAlt,
                    value: '$convertedMaxAlt ${unit.label}',
                    alignment: CrossAxisAlignment.end,
                  ),
                ),
              ],
            ),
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
    required CrossAxisAlignment alignment,
  }) {
    return Column(
      crossAxisAlignment: alignment,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
