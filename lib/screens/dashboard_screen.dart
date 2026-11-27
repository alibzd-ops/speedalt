import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_settings.dart';
import '../providers/settings_provider.dart';
import '../providers/trip_provider.dart';
import '../utils/formatters.dart';
import '../utils/unit_converter.dart';
import '../widgets/altitude_display.dart';
import '../widgets/gps_status_badge.dart';
import '../widgets/permission_dialog.dart';
import '../widgets/speed_display.dart';
import '../widgets/stat_card.dart';
import '../widgets/telemetry_chart_card.dart';
import '../widgets/trip_controls.dart';

/// The primary Cockpit Dashboard screen of SpeedAlt with 240° gauge, HUD mirror mode, and real-time GPS telemetry.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isHudMirrorMode = false;

  void _handleGpsResolution(BuildContext context, TripProvider tripProvider, SettingsProvider settingsProvider) {
    PermissionDialog.show(
      context,
      status: tripProvider.state.gpsStatus,
      strings: settingsProvider.strings,
      onRequestPermission: () => tripProvider.requestLocationPermission(),
      onOpenLocationSettings: () => tripProvider.openLocationSettings(),
      onOpenAppSettings: () => tripProvider.openAppSettings(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final tripProvider = context.watch<TripProvider>();
    final state = tripProvider.state;
    final s = settingsProvider.strings;

    final speedUnit = settingsProvider.speedUnit;
    final altitudeUnit = settingsProvider.altitudeUnit;
    final distanceUnit = settingsProvider.distanceUnit;
    final gaugeStyle = settingsProvider.gaugeStyle;

    // Convert statistics for display
    final avgSpeed = UnitConverter.convertSpeed(state.averageSpeedMs, speedUnit);
    final maxSpeed = UnitConverter.convertSpeed(state.maxSpeedMs, speedUnit);
    final distance = UnitConverter.convertDistance(state.totalDistanceMeters, distanceUnit);
    final durationText = Formatters.formatDuration(state.tripDuration);

    Widget cockpitContent = SafeArea(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (_isHudMirrorMode)
              GestureDetector(
                onTap: () => setState(() => _isHudMirrorMode = false),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    s.hudBannerText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF00E5FF),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),

            // 1. Real GPS Status Badge, Coordinates & GPS Refresh
            GpsStatusBadge(
              status: state.gpsStatus,
              accuracyMeters: state.gpsAccuracyM,
              latitude: state.latitude,
              longitude: state.longitude,
              altitudeUnit: altitudeUnit,
              strings: s,
              onStatusTap: state.gpsStatus.hasIssues
                  ? () => _handleGpsResolution(context, tripProvider, settingsProvider)
                  : null,
              onRefreshGps: () => tripProvider.refreshGpsPosition(),
            ),

            const SizedBox(height: 14),

            // 2. MAIN SPEEDOMETER (240° Analog Cockpit or Digital HUD)
            SpeedDisplay(
              currentSpeedMs: state.currentSpeedMs,
              maxSpeedMs: state.maxSpeedMs,
              unit: speedUnit,
              isTracking: state.isTracking,
              heading: state.heading,
              accelerationMs2: state.accelerationMs2,
              speedLimitInUnit: settingsProvider.activeSpeedLimitInSelectedUnit,
              gaugeStyle: gaugeStyle,
              strings: s,
            ),

            const SizedBox(height: 14),

            // 3. ALTIMETER & ELEVATION GAIN DISPLAY
            AltitudeDisplay(
              altitudeMeters: state.currentAltitudeM,
              accuracyMeters: state.altitudeAccuracyM,
              minAltitudeMeters: state.minAltitudeM,
              maxAltitudeMeters: state.maxAltitudeM,
              elevationGainMeters: state.elevationGainMeters,
              elevationLossMeters: state.elevationLossMeters,
              unit: altitudeUnit,
              strings: s,
            ),

            const SizedBox(height: 12),

            // 4. LIVE DUAL TELEMETRY CHART (Speed & Altitude Sparkline)
            TelemetryChartCard(
              speedHistoryMs: state.speedHistoryMs,
              altitudeHistoryM: state.altitudeHistoryM,
              speedUnit: speedUnit,
              altitudeUnit: altitudeUnit,
              strings: s,
            ),

            const SizedBox(height: 12),

            // 5. FOUR STATISTIC CARDS (Average, Max, Distance, Duration)
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: s.avgSpeed,
                    value: Formatters.formatStatSpeed(avgSpeed),
                    unit: speedUnit.label,
                    icon: Icons.speed_rounded,
                    iconColor: const Color(0xFF6366F1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: s.maxSpeed,
                    value: Formatters.formatStatSpeed(maxSpeed),
                    unit: speedUnit.label,
                    icon: Icons.trending_up_rounded,
                    iconColor: Colors.deepOrangeAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: s.distance,
                    value: Formatters.formatDistance(distance),
                    unit: distanceUnit.label,
                    icon: Icons.route_rounded,
                    iconColor: const Color(0xFF10B981),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: s.duration,
                    value: durationText,
                    icon: Icons.timer_outlined,
                    iconColor: Colors.amber,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 6. TRIP ACTION CONTROLS (START / PAUSE / STOP / RESET)
            TripControls(
              tripStatus: state.tripStatus,
              strings: s,
              onStart: () => tripProvider.startTrip(),
              onPause: () => tripProvider.pauseTrip(),
              onResume: () => tripProvider.resumeTrip(),
              onStop: () => tripProvider.stopTrip(),
              onReset: () => tripProvider.resetTrip(),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (_isHudMirrorMode) {
      cockpitContent = Transform.flip(
        flipX: true,
        child: cockpitContent,
      );
    }

    return Scaffold(
      backgroundColor: _isHudMirrorMode ? Colors.black : null,
      appBar: AppBar(
        backgroundColor: _isHudMirrorMode ? Colors.black : null,
        title: Text(
          s.appTitle,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        actions: [
          // Quick Gauge Style Switch (Analog Dial <-> Digital HUD)
          IconButton(
            icon: Icon(
              gaugeStyle == GaugeStyle.analogCockpit
                  ? Icons.onetwothree_rounded
                  : Icons.speed_rounded,
            ),
            tooltip: gaugeStyle == GaugeStyle.analogCockpit ? s.gaugeDigital : s.gaugeAnalog,
            onPressed: () {
              settingsProvider.setGaugeStyle(
                gaugeStyle == GaugeStyle.analogCockpit
                    ? GaugeStyle.digitalHud
                    : GaugeStyle.analogCockpit,
              );
            },
          ),
          // Windshield HUD Mirror Reflection Toggle
          IconButton(
            icon: Icon(
              Icons.flip_rounded,
              color: _isHudMirrorMode ? const Color(0xFF00E5FF) : null,
            ),
            tooltip: s.hudModeTooltip,
            onPressed: () {
              setState(() {
                _isHudMirrorMode = !_isHudMirrorMode;
              });
            },
          ),
          if (state.gpsStatus.hasIssues)
            IconButton(
              icon: Icon(state.gpsStatus.icon, color: state.gpsStatus.color),
              tooltip: s.gpsStatusLabel(state.gpsStatus),
              onPressed: () => _handleGpsResolution(context, tripProvider, settingsProvider),
            ),
        ],
      ),
      body: cockpitContent,
    );
  }
}
