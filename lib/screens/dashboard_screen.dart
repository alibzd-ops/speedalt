import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/trip_state.dart';
import '../models/user_settings.dart';
import '../providers/settings_provider.dart';
import '../providers/trip_provider.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../utils/unit_converter.dart';
import '../widgets/altimeter_gauge_display.dart';
import '../widgets/altitude_display.dart';
import '../widgets/gps_status_badge.dart';
import '../widgets/intro_splash_overlay.dart';
import '../widgets/permission_dialog.dart';
import '../widgets/speed_display.dart';
import '../widgets/stat_card.dart';
import '../widgets/telemetry_chart_card.dart';
import '../widgets/trip_controls.dart';

/// The primary Cockpit Dashboard screen of SpeedAlt with swipeable 240° Speedometer & Altimeter gauges, HUD mirror mode, and real-time GPS telemetry.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageController _gaugePageController = PageController();
  int _activeGaugePage = 0; // 0 = Speedometer Dial, 1 = Altimeter Dial
  bool _isHudMirrorMode = false;
  bool _hudFlipVertical = true;
  bool _hudLandscapeRotated = false;

  @override
  void dispose() {
    _gaugePageController.dispose();
    super.dispose();
  }

  void _switchToGaugePage(int page) {
    if (!_gaugePageController.hasClients) return;
    _gaugePageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final speedUnit = settingsProvider.speedUnit;
    final altitudeUnit = settingsProvider.altitudeUnit;
    final distanceUnit = settingsProvider.distanceUnit;
    final gaugeStyle = settingsProvider.gaugeStyle;

    // Convert statistics for display
    final currentSpeed = UnitConverter.convertSpeed(state.currentSpeedMs, speedUnit);
    final avgSpeed = UnitConverter.convertSpeed(state.averageSpeedMs, speedUnit);
    final maxSpeed = UnitConverter.convertSpeed(state.maxSpeedMs, speedUnit);
    final distance = UnitConverter.convertDistance(state.totalDistanceMeters, distanceUnit);
    final altitude = state.currentAltitudeM != null
        ? UnitConverter.convertAltitude(state.currentAltitudeM!, altitudeUnit)
        : null;
    final durationText = Formatters.formatDuration(state.tripDuration);

    if (_isHudMirrorMode) {
      return _buildDedicatedWindshieldHud(
        context: context,
        state: state,
        s: s,
        currentSpeed: currentSpeed,
        altitude: altitude,
        distance: distance,
        speedUnit: speedUnit,
        altitudeUnit: altitudeUnit,
        distanceUnit: distanceUnit,
        speedLimit: settingsProvider.activeSpeedLimitInSelectedUnit,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.appTitle,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        actions: [
          // Replay Opening Intro Sequence
          IconButton(
            icon: const Icon(Icons.play_circle_outline_rounded),
            tooltip: 'Açılış İntrosunu İzle',
            onPressed: () => IntroSplashOverlay.replay(context),
          ),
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
            icon: const Icon(Icons.flip_rounded),
            tooltip: s.hudModeTooltip,
            onPressed: () {
              setState(() {
                _isHudMirrorMode = true;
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
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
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

              const SizedBox(height: 10),

              // 2. DUAL COCKPIT SELECTOR PILL (Hız Kadranı <-> Rakım Kadranı)
              _buildCockpitGaugeSwitcher(isDark, s),

              const SizedBox(height: 6),

              // 3. SWIPEABLE DUAL-COCKPIT GAUGE (Page 0: 240° Speedometer, Page 1: 240° Altimeter & Variometer)
              SizedBox(
                height: 304,
                child: PageView(
                  controller: _gaugePageController,
                  onPageChanged: (index) {
                    setState(() {
                      _activeGaugePage = index;
                    });
                  },
                  children: [
                    Align(
                      alignment: Alignment.topCenter,
                      child: SpeedDisplay(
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
                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: AltimeterGaugeDisplay(
                        altitudeMeters: state.currentAltitudeM,
                        accuracyMeters: state.altitudeAccuracyM,
                        minAltitudeMeters: state.minAltitudeM,
                        maxAltitudeMeters: state.maxAltitudeM,
                        elevationGainMeters: state.elevationGainMeters,
                        elevationLossMeters: state.elevationLossMeters,
                        altitudeHistoryMeters: state.altitudeHistoryM,
                        unit: altitudeUnit,
                        strings: s,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // 4. ALTIMETER & ELEVATION SUMMARY CARD (Tapping switches to/from Altimeter Gauge!)
              InkWell(
                onTap: () => _switchToGaugePage(_activeGaugePage == 0 ? 1 : 0),
                borderRadius: BorderRadius.circular(18),
                child: AltitudeDisplay(
                  altitudeMeters: state.currentAltitudeM,
                  accuracyMeters: state.altitudeAccuracyM,
                  minAltitudeMeters: state.minAltitudeM,
                  maxAltitudeMeters: state.maxAltitudeM,
                  elevationGainMeters: state.elevationGainMeters,
                  elevationLossMeters: state.elevationLossMeters,
                  unit: altitudeUnit,
                  strings: s,
                ),
              ),

              const SizedBox(height: 12),

              // 5. TRIP ACTION CONTROLS (START / PAUSE / STOP / RESET) — Directly below Altitude!
              TripControls(
                tripStatus: state.tripStatus,
                strings: s,
                onStart: () => tripProvider.startTrip(),
                onPause: () => tripProvider.pauseTrip(),
                onResume: () => tripProvider.resumeTrip(),
                onStop: () => tripProvider.stopTrip(),
                onReset: () => tripProvider.resetTrip(),
              ),

              const SizedBox(height: 14),

              // 6. FOUR STATISTIC CARDS (Average, Max, Distance, Duration)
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

              const SizedBox(height: 12),

              // 7. LIVE DUAL TELEMETRY CHART (Speed & Altitude Sparkline)
              TelemetryChartCard(
                speedHistoryMs: state.speedHistoryMs,
                altitudeHistoryM: state.altitudeHistoryM,
                speedUnit: speedUnit,
                altitudeUnit: altitudeUnit,
                strings: s,
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCockpitGaugeSwitcher(bool isDark, AppStrings s) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161B22) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade300,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildGaugeTabButton(
            index: 0,
            icon: Icons.speed_rounded,
            label: s.speedGaugeTab,
            activeColor: isDark ? const Color(0xFF00E5FF) : const Color(0xFF0284C7),
            isDark: isDark,
          ),
          const SizedBox(width: 4),
          _buildGaugeTabButton(
            index: 1,
            icon: Icons.terrain_rounded,
            label: s.altitudeGaugeTab,
            activeColor: const Color(0xFF10B981),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildGaugeTabButton({
    required int index,
    required IconData icon,
    required String label,
    required Color activeColor,
    required bool isDark,
  }) {
    final isSelected = _activeGaugePage == index;
    return InkWell(
      onTap: () => _switchToGaugePage(index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: isDark ? 0.20 : 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor.withValues(alpha: 0.6) : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected
                  ? activeColor
                  : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? (isDark ? Colors.white : const Color(0xFF0F172A))
                    : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Dedicated pitch-black OLED Windshield Projector (HUD) screen with optically accurate vertical reflection (`flipY: true`).
  Widget _buildDedicatedWindshieldHud({
    required BuildContext context,
    required TripState state,
    required AppStrings s,
    required double currentSpeed,
    required double? altitude,
    required double distance,
    required SpeedUnit speedUnit,
    required AltitudeUnit altitudeUnit,
    required DistanceUnit distanceUnit,
    required double? speedLimit,
  }) {
    final isOverLimit = speedLimit != null && speedLimit > 0 && currentSpeed > speedLimit;
    final hudColor = isOverLimit ? const Color(0xFFFF3B5C) : const Color(0xFF00FFCC);
    final speedText = Formatters.formatSpeed(currentSpeed);
    final altText = Formatters.formatAltitude(altitude);
    final distText = Formatters.formatDistance(distance);
    final headingText = s.formatHeadingCardinal(state.heading);

    Widget hudProjection = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Top Compass & Speed Limit strip
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.explore_rounded, color: hudColor, size: 24),
            const SizedBox(width: 8),
            Text(
              headingText,
              style: TextStyle(
                color: hudColor,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (speedLimit != null && speedLimit > 0) ...[
              const SizedBox(width: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isOverLimit ? const Color(0xFFFF3B5C) : Colors.amberAccent,
                    width: 2.5,
                  ),
                ),
                child: Text(
                  '${s.speedLimitLabel}: ${speedLimit.round()}',
                  style: TextStyle(
                    color: isOverLimit ? const Color(0xFFFF3B5C) : Colors.amberAccent,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ],
        ),

        const SizedBox(height: 12),

        // GIANT HUD SPEED READOUT
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                speedText,
                style: TextStyle(
                  fontSize: _hudLandscapeRotated ? 175 : 148,
                  fontWeight: FontWeight.w900,
                  height: 0.92,
                  letterSpacing: -5,
                  color: hudColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  shadows: [
                    Shadow(
                      color: hudColor.withValues(alpha: 0.65),
                      blurRadius: 28,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                speedUnit.label.toUpperCase(),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: hudColor.withValues(alpha: 0.85),
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Bottom Altitude & Distance High-Contrast Strip
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: [
                Text(
                  s.mapAltitude,
                  style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$altText ${altitudeUnit.label}',
                  style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            Container(width: 2, height: 48, color: Colors.white24),
            Column(
              children: [
                Text(
                  s.mapDistance,
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$distText ${distanceUnit.label}',
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );

    if (_hudLandscapeRotated) {
      hudProjection = RotatedBox(
        quarterTurns: 1,
        child: hudProjection,
      );
    }

    hudProjection = Transform.flip(
      flipY: _hudFlipVertical,
      flipX: !_hudFlipVertical,
      child: hudProjection,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Non-mirrored top control bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF00FFCC),
                      side: const BorderSide(color: Color(0xFF00FFCC), width: 1.2),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    onPressed: () {
                      setState(() {
                        _hudFlipVertical = !_hudFlipVertical;
                      });
                    },
                    icon: Icon(
                      _hudFlipVertical ? Icons.swap_vert_rounded : Icons.swap_horiz_rounded,
                      size: 18,
                    ),
                    label: Text(
                      _hudFlipVertical ? s.hudFlipVertical : s.hudFlipHorizontal,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ),

                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    onPressed: () {
                      setState(() {
                        _hudLandscapeRotated = !_hudLandscapeRotated;
                      });
                    },
                    icon: const Icon(Icons.screen_rotation_rounded, size: 16),
                    label: Text(
                      s.hudRotateLandscape,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),

                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.redAccent.withValues(alpha: 0.25),
                      foregroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    onPressed: () {
                      setState(() {
                        _isHudMirrorMode = false;
                      });
                    },
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text(
                      s.hudExit,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onDoubleTap: () => setState(() => _isHudMirrorMode = false),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Center(child: hudProjection),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
