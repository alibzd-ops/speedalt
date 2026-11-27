import 'package:flutter/material.dart';
import '../models/gps_status.dart';
import '../models/user_settings.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../utils/unit_converter.dart';

/// Displays real-time GPS connectivity status badge, accuracy, refresh button, and latitude/longitude coordinates.
/// Strictly height-locked rows so status text changes never cause vertical jumping.
class GpsStatusBadge extends StatelessWidget {
  final GpsStatus status;
  final double? accuracyMeters;
  final double? latitude;
  final double? longitude;
  final AltitudeUnit altitudeUnit;
  final AppStrings strings;
  final VoidCallback? onStatusTap;
  final VoidCallback? onRefreshGps;

  const GpsStatusBadge({
    super.key,
    required this.status,
    required this.accuracyMeters,
    required this.latitude,
    required this.longitude,
    required this.altitudeUnit,
    this.strings = const AppStrings(AppLanguage.tr),
    this.onStatusTap,
    this.onRefreshGps,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final formattedAccuracy = Formatters.formatAccuracy(accuracyMeters, altitudeUnit);
    final formattedLat = Formatters.formatLatitude(latitude);
    final formattedLon = Formatters.formatLongitude(longitude);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B22) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Fixed 22px height GPS Status Row + Accuracy
          SizedBox(
            height: 22,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onStatusTap ?? onRefreshGps,
                    borderRadius: BorderRadius.circular(20),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: status.color,
                            boxShadow: [
                              BoxShadow(
                                color: status.color.withValues(alpha: 0.55),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            strings.gpsStatusLabel(status),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white70 : const Color(0xFF334155),
                            ),
                          ),
                        ),
                        if (status.hasIssues) ...[
                          const SizedBox(width: 4),
                          Icon(Icons.arrow_forward_ios_rounded, size: 10, color: status.color),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.my_location_rounded,
                      size: 13,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${strings.gpsAccuracyPrefix}: $formattedAccuracy',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 12, thickness: 0.5),

          // Fixed 24px height Coordinates Row + Real GPS Refresh Action
          SizedBox(
            height: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.explore_outlined,
                        size: 13,
                        color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${strings.latitudeShort}: $formattedLat   ${strings.longitudeShort}: $formattedLon',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (onRefreshGps != null) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onRefreshGps,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? Colors.white24 : Colors.grey.shade300,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.gps_fixed_rounded,
                            size: 11,
                            color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF0284C7),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            strings.gpsRefreshLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white70 : const Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
