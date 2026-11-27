import 'package:latlong2/latlong.dart';
import 'gps_status.dart';

enum TripStatus {
  idle,
  running,
  paused,
  stopped,
}

/// Represents the active state of real GPS speed, altitude, position, and trip metrics.
class TripState {
  final TripStatus tripStatus;
  final GpsStatus gpsStatus;
  final double currentSpeedMs;
  final double maxSpeedMs;
  final double averageSpeedMs;
  final double? currentAltitudeM;
  final double? altitudeAccuracyM;
  final double? minAltitudeM;
  final double? maxAltitudeM;
  final double elevationGainMeters;
  final double elevationLossMeters;
  final double accelerationMs2;
  final double totalDistanceMeters;
  final Duration tripDuration;
  final Duration movingDuration;
  final double? latitude;
  final double? longitude;
  final double? gpsAccuracyM;
  final double? heading;
  final List<LatLng> routeTrail;
  final List<double> speedHistoryMs;
  final List<double> altitudeHistoryM;

  const TripState({
    this.tripStatus = TripStatus.idle,
    this.gpsStatus = GpsStatus.searching,
    this.currentSpeedMs = 0.0,
    this.maxSpeedMs = 0.0,
    this.averageSpeedMs = 0.0,
    this.currentAltitudeM,
    this.altitudeAccuracyM,
    this.minAltitudeM,
    this.maxAltitudeM,
    this.elevationGainMeters = 0.0,
    this.elevationLossMeters = 0.0,
    this.accelerationMs2 = 0.0,
    this.totalDistanceMeters = 0.0,
    this.tripDuration = Duration.zero,
    this.movingDuration = Duration.zero,
    this.latitude,
    this.longitude,
    this.gpsAccuracyM,
    this.heading,
    this.routeTrail = const [],
    this.speedHistoryMs = const [],
    this.altitudeHistoryM = const [],
  });

  bool get isTracking => tripStatus == TripStatus.running;
  bool get isPaused => tripStatus == TripStatus.paused;
  bool get isStopped => tripStatus == TripStatus.stopped;
  bool get isIdle => tripStatus == TripStatus.idle;

  bool get isAltitudeAccuracyPoor =>
      altitudeAccuracyM != null && altitudeAccuracyM! > 25.0;

  TripState copyWith({
    TripStatus? tripStatus,
    GpsStatus? gpsStatus,
    double? currentSpeedMs,
    double? maxSpeedMs,
    double? averageSpeedMs,
    double? currentAltitudeM,
    double? altitudeAccuracyM,
    double? minAltitudeM,
    double? maxAltitudeM,
    double? elevationGainMeters,
    double? elevationLossMeters,
    double? accelerationMs2,
    double? totalDistanceMeters,
    Duration? tripDuration,
    Duration? movingDuration,
    double? latitude,
    double? longitude,
    double? gpsAccuracyM,
    double? heading,
    List<LatLng>? routeTrail,
    List<double>? speedHistoryMs,
    List<double>? altitudeHistoryM,
    bool clearCoordinates = false,
    bool clearMinMaxAltitude = false,
  }) {
    return TripState(
      tripStatus: tripStatus ?? this.tripStatus,
      gpsStatus: gpsStatus ?? this.gpsStatus,
      currentSpeedMs: currentSpeedMs ?? this.currentSpeedMs,
      maxSpeedMs: maxSpeedMs ?? this.maxSpeedMs,
      averageSpeedMs: averageSpeedMs ?? this.averageSpeedMs,
      currentAltitudeM: currentAltitudeM ?? this.currentAltitudeM,
      altitudeAccuracyM: altitudeAccuracyM ?? this.altitudeAccuracyM,
      minAltitudeM: clearMinMaxAltitude ? null : (minAltitudeM ?? this.minAltitudeM),
      maxAltitudeM: clearMinMaxAltitude ? null : (maxAltitudeM ?? this.maxAltitudeM),
      elevationGainMeters: elevationGainMeters ?? this.elevationGainMeters,
      elevationLossMeters: elevationLossMeters ?? this.elevationLossMeters,
      accelerationMs2: accelerationMs2 ?? this.accelerationMs2,
      totalDistanceMeters: totalDistanceMeters ?? this.totalDistanceMeters,
      tripDuration: tripDuration ?? this.tripDuration,
      movingDuration: movingDuration ?? this.movingDuration,
      latitude: clearCoordinates ? null : (latitude ?? this.latitude),
      longitude: clearCoordinates ? null : (longitude ?? this.longitude),
      gpsAccuracyM: clearCoordinates ? null : (gpsAccuracyM ?? this.gpsAccuracyM),
      heading: heading ?? this.heading,
      routeTrail: routeTrail ?? this.routeTrail,
      speedHistoryMs: speedHistoryMs ?? this.speedHistoryMs,
      altitudeHistoryM: altitudeHistoryM ?? this.altitudeHistoryM,
    );
  }

  /// Initial idle state.
  static const initial = TripState();
}
