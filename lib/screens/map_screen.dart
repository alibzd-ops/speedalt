import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/gps_status.dart';
import '../providers/settings_provider.dart';
import '../providers/trip_provider.dart';
import '../utils/formatters.dart';
import '../utils/unit_converter.dart';

/// Interactive world map screen showing real-time GPS location, direction, route breadcrumbs, and floating telemetry HUD.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  bool _autoFollowUser = true;
  bool _useDarkStyle = true;
  double _currentZoom = 15.0;
  LatLng? _lastMovedPos;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _pulseAnimation = Tween<double>(begin: 0.6, end: 1.4).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _safeMove(LatLng target, double zoom) {
    try {
      _mapController.move(target, zoom);
    } catch (_) {}
  }

  void _recenter(double lat, double lng) {
    setState(() {
      _autoFollowUser = true;
    });
    _safeMove(LatLng(lat, lng), _currentZoom);
  }

  void _zoomIn() {
    _currentZoom = (_currentZoom + 1).clamp(3.0, 18.0);
    try {
      _safeMove(_mapController.camera.center, _currentZoom);
    } catch (_) {}
  }

  void _zoomOut() {
    _currentZoom = (_currentZoom - 1).clamp(3.0, 18.0);
    try {
      _safeMove(_mapController.camera.center, _currentZoom);
    } catch (_) {}
  }

  void _fitRoute(List<LatLng> points) {
    if (points.length < 2) return;
    setState(() {
      _autoFollowUser = false;
    });
    try {
      final bounds = LatLngBounds.fromPoints(points);
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.fromLTRB(48, 140, 48, 120),
          maxZoom: 17.0,
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final tripProvider = context.watch<TripProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final tripState = tripProvider.state;
    final s = settingsProvider.strings;

    final lat = tripState.latitude;
    final lng = tripState.longitude;
    final hasLocation = lat != null && lng != null;
    final currentPos = hasLocation ? LatLng(lat, lng) : const LatLng(39.9334, 32.8597);

    // Smooth auto-follow only when position changes meaningfully
    if (hasLocation && _autoFollowUser) {
      final changed = _lastMovedPos == null ||
          (_lastMovedPos!.latitude - currentPos.latitude).abs() > 0.00001 ||
          (_lastMovedPos!.longitude - currentPos.longitude).abs() > 0.00001;
      if (changed) {
        _lastMovedPos = currentPos;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            try {
              _safeMove(currentPos, _mapController.camera.zoom);
            } catch (_) {}
          }
        });
      }
    }

    final speedUnit = settingsProvider.speedUnit;
    final altUnit = settingsProvider.altitudeUnit;
    final distUnit = settingsProvider.distanceUnit;

    final speedVal = UnitConverter.convertSpeed(tripState.currentSpeedMs, speedUnit);
    final maxSpeedVal = UnitConverter.convertSpeed(tripState.maxSpeedMs, speedUnit);
    final altVal = tripState.currentAltitudeM != null
        ? UnitConverter.convertAltitude(tripState.currentAltitudeM!, altUnit)
        : null;
    final distVal = UnitConverter.convertDistance(tripState.totalDistanceMeters, distUnit);

    final formattedSpeed = Formatters.formatSpeed(speedVal);
    final formattedMaxSpeed = Formatters.formatStatSpeed(maxSpeedVal);
    final formattedAlt = Formatters.formatAltitude(altVal);
    final formattedDist = Formatters.formatDistance(distVal);
    final formattedDuration = Formatters.formatDuration(tripState.tripDuration);
    final formattedHeading = s.formatHeadingCardinal(tripState.heading);

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: Stack(
        children: [
          // 1. Flutter Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: currentPos,
              initialZoom: _currentZoom,
              minZoom: 3.0,
              maxZoom: 18.0,
              onPositionChanged: (pos, hasGesture) {
                _currentZoom = pos.zoom;
                if (hasGesture && _autoFollowUser) {
                  setState(() {
                    _autoFollowUser = false;
                  });
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _useDarkStyle
                    ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
                    : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.bzdstudio.hizolcer',
              ),

              // Breadcrumb Route Trail
              if (tripState.routeTrail.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: tripState.routeTrail,
                      color: AppTheme.darkPrimary.withAlpha(75),
                      strokeWidth: 9.0,
                    ),
                    Polyline(
                      points: tripState.routeTrail,
                      color: AppTheme.darkPrimary,
                      strokeWidth: 4.2,
                    ),
                  ],
                ),

              // Accuracy Circle
              if (hasLocation && tripState.gpsAccuracyM != null && tripState.gpsAccuracyM! < 200)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: currentPos,
                      radius: math.min(tripState.gpsAccuracyM! * 0.8, 80.0),
                      useRadiusInMeter: false,
                      color: AppTheme.darkPrimary.withAlpha(30),
                      borderColor: AppTheme.darkPrimary.withAlpha(120),
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),

              // Start point marker + Current User Location & Bearing Marker
              MarkerLayer(
                markers: [
                  if (tripState.routeTrail.length > 2)
                    Marker(
                      point: tripState.routeTrail.first,
                      width: 22,
                      height: 22,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF10B981),
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: const [
                            BoxShadow(color: Colors.black54, blurRadius: 6),
                          ],
                        ),
                      ),
                    ),
                  if (hasLocation)
                    Marker(
                      point: currentPos,
                      width: 64,
                      height: 64,
                      child: AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 38 * _pulseAnimation.value,
                                height: 38 * _pulseAnimation.value,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.darkPrimary.withAlpha(
                                    ((1.4 - _pulseAnimation.value) * 120).clamp(0, 255).toInt(),
                                  ),
                                ),
                              ),
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.darkCard,
                                  border: Border.all(color: AppTheme.darkPrimary, width: 2.5),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.darkPrimary.withAlpha(150),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: tripState.heading != null
                                      ? Transform.rotate(
                                          angle: (tripState.heading! * math.pi / 180),
                                          child: const Icon(
                                            Icons.navigation_rounded,
                                            size: 20,
                                            color: AppTheme.darkPrimary,
                                          ),
                                        )
                                      : Container(
                                          width: 12,
                                          height: 12,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppTheme.darkPrimary,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),

          // 2. Top Floating Telemetry HUD + Secondary Telemetry Strip
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard.withAlpha(235),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.darkPrimary.withAlpha(90), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(160),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Speed
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.mapSpeed,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white70,
                                  ),
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      formattedSpeed,
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.darkPrimary,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      speedUnit.label,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            Container(height: 34, width: 1, color: Colors.white12),

                            // Altitude
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  s.mapAltitude,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white70,
                                  ),
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      formattedAlt,
                                      style: const TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.darkSecondary,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      altUnit.label,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            Container(height: 34, width: 1, color: Colors.white12),

                            // Distance
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  s.mapDistance,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white70,
                                  ),
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      formattedDist,
                                      style: const TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      distUnit.label,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Divider(height: 14, color: Colors.white12),
                        // Sub-strip: Heading, Max Speed, Duration
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildHudSubMetric(Icons.explore_rounded, formattedHeading, const Color(0xFF38BDF8)),
                            _buildHudSubMetric(
                              Icons.trending_up_rounded,
                              '${s.mapMaxSpeed}: $formattedMaxSpeed ${speedUnit.label}',
                              Colors.deepOrangeAccent,
                            ),
                            _buildHudSubMetric(Icons.timer_outlined, formattedDuration, Colors.amber),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Waiting for Real GPS Overlay with direct Permission / Refresh action
          if (!hasLocation && tripState.gpsStatus != GpsStatus.ready)
            Positioned(
              bottom: 24,
              left: 16,
              right: 76,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard.withAlpha(240),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.orangeAccent.withAlpha(150)),
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.orangeAccent),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.mapSearchingGps,
                        style: const TextStyle(
                          color: Colors.orangeAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.darkPrimary.withAlpha(45),
                        foregroundColor: AppTheme.darkPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                      ),
                      onPressed: () => tripProvider.refreshGpsPosition(),
                      child: Text(
                        s.mapEnableGps,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // 4. Map Action Buttons (Right Side)
          Positioned(
            right: 16,
            bottom: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Fit Route Bounds if route exists
                if (tripState.routeTrail.length >= 2) ...[
                  _buildMapFab(
                    icon: Icons.route_rounded,
                    tooltip: s.mapFitRoute,
                    onTap: () => _fitRoute(tripState.routeTrail),
                  ),
                  const SizedBox(height: 10),
                ],

                // Style switch
                _buildMapFab(
                  icon: _useDarkStyle ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
                  tooltip: _useDarkStyle ? s.mapLightTooltip : s.mapDarkTooltip,
                  onTap: () {
                    setState(() {
                      _useDarkStyle = !_useDarkStyle;
                    });
                  },
                ),
                const SizedBox(height: 10),

                // Zoom In
                _buildMapFab(
                  icon: Icons.add,
                  tooltip: s.mapZoomIn,
                  onTap: _zoomIn,
                ),
                const SizedBox(height: 8),

                // Zoom Out
                _buildMapFab(
                  icon: Icons.remove,
                  tooltip: s.mapZoomOut,
                  onTap: _zoomOut,
                ),
                const SizedBox(height: 10),

                // Recenter & Auto-Follow User
                _buildMapFab(
                  icon: _autoFollowUser ? Icons.gps_fixed : Icons.gps_not_fixed,
                  tooltip: s.mapRecenter,
                  isActive: _autoFollowUser,
                  onTap: () {
                    if (hasLocation) {
                      _recenter(lat, lng);
                    } else {
                      tripProvider.refreshGpsPosition();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHudSubMetric(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.white70,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildMapFab({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: AppTheme.darkCard.withAlpha(230),
        shape: BoxShape.circle,
        border: Border.all(
          color: isActive ? AppTheme.darkPrimary : Colors.white24,
          width: isActive ? 2.0 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: isActive ? AppTheme.darkPrimary.withAlpha(80) : Colors.black45,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(
          icon,
          size: 22,
          color: isActive ? AppTheme.darkPrimary : Colors.white,
        ),
        tooltip: tooltip,
        onPressed: onTap,
      ),
    );
  }
}
