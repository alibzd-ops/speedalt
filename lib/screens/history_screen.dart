import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/trip_record.dart';
import '../providers/settings_provider.dart';
import '../providers/trip_provider.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../utils/unit_converter.dart';

/// Trip History screen displaying all-time driving milestones and saved real GPS trip telemetry logs.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _confirmClearAll(
    BuildContext context,
    TripProvider tripProvider,
    AppStrings s,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.historyClearConfirmTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(s.historyClearConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.historyClearAll),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await tripProvider.clearTripHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final tripProvider = context.watch<TripProvider>();
    final records = tripProvider.tripHistory;
    final s = settingsProvider.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final speedUnit = settingsProvider.speedUnit;
    final distUnit = settingsProvider.distanceUnit;
    final altUnit = settingsProvider.altitudeUnit;

    // Aggregate all-time metrics
    final totalDistanceMeters = records.fold<double>(0.0, (sum, r) => sum + r.distanceMeters);
    final allTimeMaxSpeedMs = records.isEmpty
        ? 0.0
        : records.map((r) => r.maxSpeedMs).reduce(math.max);

    final totalDistConverted = UnitConverter.convertDistance(totalDistanceMeters, distUnit);
    final topSpeedConverted = UnitConverter.convertSpeed(allTimeMaxSpeedMs, speedUnit);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.historyTitle),
        actions: [
          if (records.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
              tooltip: s.historyClearAll,
              onPressed: () => _confirmClearAll(context, tripProvider, s),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        children: [
          // All-Time Summary Hero Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : [const Color(0xFF0284C7), const Color(0xFF2563EB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? const Color(0xFF00E5FF).withValues(alpha: 0.3) : Colors.transparent,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildHeroStat(
                  label: s.historyTotalDistance,
                  value: '${Formatters.formatDistance(totalDistConverted)} ${distUnit.label}',
                  icon: Icons.route_rounded,
                  accent: const Color(0xFF10B981),
                ),
                Container(width: 1, height: 40, color: Colors.white24),
                _buildHeroStat(
                  label: s.historyTotalTrips,
                  value: '${records.length}',
                  icon: Icons.flag_rounded,
                  accent: const Color(0xFF00E5FF),
                ),
                Container(width: 1, height: 40, color: Colors.white24),
                _buildHeroStat(
                  label: s.historyAllTimeMaxSpeed,
                  value: '${Formatters.formatStatSpeed(topSpeedConverted)} ${speedUnit.label}',
                  icon: Icons.local_fire_department_rounded,
                  accent: Colors.orangeAccent,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          if (records.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161B22) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.history_toggle_off_rounded,
                    size: 56,
                    color: isDark ? const Color(0xFF00E5FF).withValues(alpha: 0.6) : const Color(0xFF0284C7),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    s.historyEmptyTitle,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.historyEmptySubtitle,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...records.map(
              (record) => _buildTripRecordCard(
                context: context,
                record: record,
                isDark: isDark,
                s: s,
                speedUnit: speedUnit,
                distUnit: distUnit,
                altUnit: altUnit,
                onDelete: () => tripProvider.deleteTripRecord(record.id),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeroStat({
    required String label,
    required String value,
    required IconData icon,
    required Color accent,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: accent, size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildTripRecordCard({
    required BuildContext context,
    required TripRecord record,
    required bool isDark,
    required AppStrings s,
    required SpeedUnit speedUnit,
    required DistanceUnit distUnit,
    required AltitudeUnit altUnit,
    required VoidCallback onDelete,
  }) {
    final dateStr = DateFormat('dd.MM.yyyy • HH:mm').format(record.startTime);
    final distVal = Formatters.formatDistance(
      UnitConverter.convertDistance(record.distanceMeters, distUnit),
    );
    final avgVal = Formatters.formatStatSpeed(
      UnitConverter.convertSpeed(record.avgSpeedMs, speedUnit),
    );
    final maxVal = Formatters.formatStatSpeed(
      UnitConverter.convertSpeed(record.maxSpeedMs, speedUnit),
    );
    final gainVal = Formatters.formatAltitude(
      UnitConverter.convertAltitude(record.elevationGainM, altUnit),
    );
    final maxAltVal = record.maxAltitudeM != null
        ? Formatters.formatAltitude(UnitConverter.convertAltitude(record.maxAltitudeM!, altUnit))
        : '--';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B22) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 14,
                    color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF0284C7),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    dateStr,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      s.gpsBadge,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ),
                ],
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded, size: 18),
                tooltip: s.historyDelete,
                onPressed: onDelete,
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildRecordMetric(s.distance, '$distVal ${distUnit.label}', isDark),
              _buildRecordMetric(s.duration, Formatters.formatDuration(record.duration), isDark),
              _buildRecordMetric(s.avgSpeed, '$avgVal ${speedUnit.label}', isDark),
              _buildRecordMetric(s.maxSpeed, '$maxVal ${speedUnit.label}', isDark),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildRecordMetric(
                s.movingTime,
                Formatters.formatDuration(record.movingDuration),
                isDark,
              ),
              _buildRecordMetric(s.elevationGain, '+$gainVal ${altUnit.label}', isDark),
              _buildRecordMetric('${s.maxAlt} ${s.mapAltitude}', '$maxAltVal ${altUnit.label}', isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecordMetric(String label, String value, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
