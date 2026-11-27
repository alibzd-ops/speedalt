import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../models/gps_status.dart';
import '../models/trip_record.dart';
import '../models/trip_state.dart';
import '../services/ad_service.dart';
import '../services/altimeter_service.dart';
import '../services/location_service.dart';
import '../services/wakelock_service.dart';
import 'settings_provider.dart';

/// Provider managing real-time hardware GPS trip tracking, metrics calculation, and trip history.
class TripProvider with ChangeNotifier, WidgetsBindingObserver {
  final LocationService locationService;
  final AltimeterService altimeterService;
  final WakelockService wakelockService;
  final SettingsProvider settingsProvider;

  TripState _state = TripState.initial;
  StreamSubscription<Position>? _positionSubscription;
  Timer? _tripTimer;
  bool _didAutoRequestPermission = false;

  // Active trip calculation accumulators
  DateTime? _tripStartTime;
  double _distanceAccumulatorMeters = 0.0;
  double _maxSpeedMs = 0.0;
  int _tripSeconds = 0;
  int _movingSeconds = 0;
  double? _minAltitudeM;
  double? _maxAltitudeM;
  double _elevationGainM = 0.0;
  double _elevationLossM = 0.0;
  double? _lastAltitudeAnchorM;
  double _lastSpeedForAccelMs = 0.0;
  DateTime? _lastAccelTime;
  DateTime? _lastSpeedAlertTime;
  final List<LatLng> _routeCoordinates = [];
  final List<double> _speedHistoryMs = [];
  final List<double> _altitudeHistoryM = [];
  List<TripRecord> _tripHistory = [];

  TripProvider({
    required this.locationService,
    required this.altimeterService,
    required this.wakelockService,
    required this.settingsProvider,
  }) {
    WidgetsBinding.instance.addObserver(this);
    _tripHistory = settingsProvider.settingsService.loadTripHistory();
    initGps();
  }

  TripState get state => _state;
  List<TripRecord> get tripHistory => List.unmodifiable(_tripHistory);

  /// Checks initial GPS permission, requests permission on first launch, acquires immediate GPS fix, and starts continuous stream.
  Future<void> initGps() async {
    try {
      var status = await locationService.checkStatus();
      if (status == GpsStatus.permissionDenied && !_didAutoRequestPermission) {
        _didAutoRequestPermission = true;
        await locationService.requestPermission();
        status = await locationService.checkStatus();
      }
      _state = _state.copyWith(gpsStatus: status);
      notifyListeners();

      if (status == GpsStatus.searching || status == GpsStatus.ready) {
        _startPositionStream();
        // Immediately request an initial position fix so coordinates & altitude show without waiting
        final initialPos = await locationService.getInitialPosition();
        if (initialPos != null) {
          _onPositionUpdate(initialPos);
        }
      }
    } catch (_) {
      _state = _state.copyWith(gpsStatus: GpsStatus.poorSignal);
      notifyListeners();
    }
  }

  /// Requests user permission for foreground location and immediately refreshes GPS lock.
  Future<LocationPermission> requestLocationPermission() async {
    final permission = await locationService.requestPermission();
    await initGps();
    return permission;
  }

  /// Manually refreshes current GPS position and elevation.
  Future<void> refreshGpsPosition() async {
    final status = await locationService.checkStatus();
    if (status.hasIssues) {
      await requestLocationPermission();
      return;
    }
    _startPositionStream();
    final pos = await locationService.getInitialPosition();
    if (pos != null) {
      _onPositionUpdate(pos);
    }
  }

  /// Opens system location settings.
  Future<void> openLocationSettings() async {
    await locationService.openLocationSettings();
  }

  /// Opens app settings in device settings.
  Future<void> openAppSettings() async {
    await locationService.openAppSettings();
  }

  /// Starts listening to device GPS stream.
  void _startPositionStream() {
    _positionSubscription?.cancel();
    _positionSubscription = locationService.getPositionStream().listen(
      _onPositionUpdate,
      onError: (error) {
        _state = _state.copyWith(gpsStatus: GpsStatus.poorSignal);
        notifyListeners();
      },
    );
  }

  /// Handles incoming real GPS position update from device.
  void _onPositionUpdate(Position position) {
    final smoothing = settingsProvider.gpsSmoothing;
    final processed = locationService.processPosition(position, smoothing);

    // If horizontal accuracy is reasonable (or if we have valid coordinates on a 2D fix), mark ready
    GpsStatus currentStatus = GpsStatus.ready;
    if (position.accuracy > smoothing.accuracyThresholdMeters * 2.5) {
      currentStatus = GpsStatus.poorSignal;
    }

    final altReading = altimeterService.getReading(position);
    double? altitudeM = altReading?.altitudeMeters;
    final altAccuracy = altReading?.accuracyMeters ??
        (position.altitudeAccuracy > 0 ? position.altitudeAccuracy : null);
    final heading = position.heading >= 0 ? position.heading : null;

    // If device returned a 2D fix (altitude == 0/null), resolve real terrain elevation asynchronously
    if (altitudeM == null && !position.latitude.isNaN && !position.longitude.isNaN) {
      altimeterService
          .fetchTerrainElevationIfNeeded(position.latitude, position.longitude)
          .then((demAlt) {
        if (demAlt != null && _state.currentAltitudeM == null) {
          _updateAltitudeMetrics(demAlt, 8.0);
        }
      });
    }

    if (processed == null) {
      _state = _state.copyWith(
        gpsStatus: currentStatus,
        gpsAccuracyM: position.accuracy,
        heading: heading,
      );
      notifyListeners();
      return;
    }

    _applyTelemetryUpdate(
      speedMs: processed.currentSpeedMs,
      distanceDeltaMeters: processed.distanceDeltaMeters,
      altitudeM: altitudeM ?? _state.currentAltitudeM,
      altitudeAccuracyM: altAccuracy ?? _state.altitudeAccuracyM,
      latitude: processed.latitude,
      longitude: processed.longitude,
      gpsAccuracyM: processed.accuracyMeters,
      heading: heading,
      isValidForMaxSpeed: processed.isValidForMaxSpeed,
      gpsStatus: currentStatus,
    );
  }

  void _updateAltitudeMetrics(double altitudeM, double? accuracyM) {
    if (_minAltitudeM == null || altitudeM < _minAltitudeM!) {
      _minAltitudeM = altitudeM;
    }
    if (_maxAltitudeM == null || altitudeM > _maxAltitudeM!) {
      _maxAltitudeM = altitudeM;
    }
    _state = _state.copyWith(
      currentAltitudeM: altitudeM,
      altitudeAccuracyM: accuracyM,
      minAltitudeM: _minAltitudeM,
      maxAltitudeM: _maxAltitudeM,
    );
    notifyListeners();
  }

  void _applyTelemetryUpdate({
    required double speedMs,
    required double distanceDeltaMeters,
    required double? altitudeM,
    required double? altitudeAccuracyM,
    required double latitude,
    required double longitude,
    required double gpsAccuracyM,
    required double? heading,
    required bool isValidForMaxSpeed,
    required GpsStatus gpsStatus,
  }) {
    final now = DateTime.now();
    double accelMs2 = _state.accelerationMs2;
    if (_lastAccelTime != null) {
      final dt = now.difference(_lastAccelTime!).inMilliseconds / 1000.0;
      if (dt >= 0.25) {
        final rawAccel = (speedMs - _lastSpeedForAccelMs) / dt;
        accelMs2 = (accelMs2 * 0.4) + (rawAccel.clamp(-12.0, 12.0) * 0.6);
        _lastSpeedForAccelMs = speedMs;
        _lastAccelTime = now;
      }
    } else {
      _lastSpeedForAccelMs = speedMs;
      _lastAccelTime = now;
    }

    // Check speed limit alert
    final limitKmh = settingsProvider.speedLimitKmh;
    if (limitKmh > 0 && settingsProvider.hapticAlerts) {
      final currentKmh = speedMs * 3.6;
      if (currentKmh > limitKmh) {
        if (_lastSpeedAlertTime == null ||
            now.difference(_lastSpeedAlertTime!).inSeconds >= 10) {
          _lastSpeedAlertTime = now;
          HapticFeedback.mediumImpact();
        }
      }
    }

    // Track min/max altitude even passively once a valid altitude reading arrives
    if (altitudeM != null && !altitudeM.isNaN) {
      if (_minAltitudeM == null || altitudeM < _minAltitudeM!) {
        _minAltitudeM = altitudeM;
      }
      if (_maxAltitudeM == null || altitudeM > _maxAltitudeM!) {
        _maxAltitudeM = altitudeM;
      }
    }

    if (_state.isTracking) {
      _distanceAccumulatorMeters += distanceDeltaMeters;

      if (isValidForMaxSpeed && speedMs > _maxSpeedMs) {
        _maxSpeedMs = speedMs;
      }

      if (altitudeM != null && !altitudeM.isNaN) {
        if (_lastAltitudeAnchorM == null) {
          _lastAltitudeAnchorM = altitudeM;
        } else {
          final altDiff = altitudeM - _lastAltitudeAnchorM!;
          if (altDiff.abs() >= 1.5) {
            if (altDiff > 0) {
              _elevationGainM += altDiff;
            } else {
              _elevationLossM += altDiff.abs();
            }
            _lastAltitudeAnchorM = altitudeM;
          }
        }
      }

      final currentLatLng = LatLng(latitude, longitude);
      if (_routeCoordinates.isEmpty) {
        _routeCoordinates.add(currentLatLng);
      } else {
        final lastPoint = _routeCoordinates.last;
        final dLat = (currentLatLng.latitude - lastPoint.latitude).abs();
        final dLng = (currentLatLng.longitude - lastPoint.longitude).abs();
        if (dLat > 0.00003 || dLng > 0.00003) {
          _routeCoordinates.add(currentLatLng);
        }
      }

      double avgSpeedMs = 0.0;
      if (_movingSeconds > 0) {
        avgSpeedMs = _distanceAccumulatorMeters / _movingSeconds;
      } else if (_tripSeconds > 0 && _distanceAccumulatorMeters > 0) {
        avgSpeedMs = _distanceAccumulatorMeters / _tripSeconds;
      }

      _state = _state.copyWith(
        gpsStatus: gpsStatus,
        currentSpeedMs: speedMs,
        maxSpeedMs: _maxSpeedMs,
        averageSpeedMs: avgSpeedMs,
        currentAltitudeM: altitudeM,
        altitudeAccuracyM: altitudeAccuracyM,
        minAltitudeM: _minAltitudeM,
        maxAltitudeM: _maxAltitudeM,
        elevationGainMeters: _elevationGainM,
        elevationLossMeters: _elevationLossM,
        accelerationMs2: accelMs2,
        totalDistanceMeters: _distanceAccumulatorMeters,
        latitude: latitude,
        longitude: longitude,
        gpsAccuracyM: gpsAccuracyM,
        heading: heading,
        routeTrail: List.unmodifiable(_routeCoordinates),
      );
    } else if (_state.isStopped) {
      _state = _state.copyWith(
        gpsStatus: gpsStatus,
        currentAltitudeM: altitudeM,
        altitudeAccuracyM: altitudeAccuracyM,
        minAltitudeM: _minAltitudeM,
        maxAltitudeM: _maxAltitudeM,
        latitude: latitude,
        longitude: longitude,
        gpsAccuracyM: gpsAccuracyM,
        heading: heading,
      );
    } else {
      _state = _state.copyWith(
        gpsStatus: gpsStatus,
        currentSpeedMs: _state.isPaused ? 0.0 : speedMs,
        currentAltitudeM: altitudeM,
        altitudeAccuracyM: altitudeAccuracyM,
        minAltitudeM: _minAltitudeM,
        maxAltitudeM: _maxAltitudeM,
        accelerationMs2: _state.isPaused ? 0.0 : accelMs2,
        latitude: latitude,
        longitude: longitude,
        gpsAccuracyM: gpsAccuracyM,
        heading: heading,
      );
    }

    notifyListeners();
  }

  void _resetAccumulators() {
    _distanceAccumulatorMeters = 0.0;
    _maxSpeedMs = 0.0;
    _tripSeconds = 0;
    _movingSeconds = 0;
    _minAltitudeM = _state.currentAltitudeM;
    _maxAltitudeM = _state.currentAltitudeM;
    _elevationGainM = 0.0;
    _elevationLossM = 0.0;
    _lastAltitudeAnchorM = _state.currentAltitudeM;
    _lastSpeedForAccelMs = 0.0;
    _lastAccelTime = null;
    _routeCoordinates.clear();
    if (_state.latitude != null && _state.longitude != null) {
      _routeCoordinates.add(LatLng(_state.latitude!, _state.longitude!));
    }
    _speedHistoryMs.clear();
    _altitudeHistoryM.clear();
  }

  /// Starts a new real GPS trip session.
  Future<void> startTrip() async {
    final status = await locationService.checkStatus();
    if (status.hasIssues) {
      await requestLocationPermission();
    }
    locationService.resetFilter();
    _startPositionStream();

    _resetAccumulators();
    _tripStartTime = DateTime.now();

    _state = _state.copyWith(
      tripStatus: TripStatus.running,
      currentSpeedMs: 0.0,
      maxSpeedMs: 0.0,
      averageSpeedMs: 0.0,
      elevationGainMeters: 0.0,
      elevationLossMeters: 0.0,
      accelerationMs2: 0.0,
      totalDistanceMeters: 0.0,
      tripDuration: Duration.zero,
      movingDuration: Duration.zero,
      routeTrail: List.unmodifiable(_routeCoordinates),
      speedHistoryMs: const [],
      altitudeHistoryM: const [],
    );
    notifyListeners();

    _startTripTimer();

    // Trigger AdMob interstitial ad & start 90s interval
    AdService.instance.startTripAdSchedule();

    if (settingsProvider.keepScreenAwake) {
      await wakelockService.enable();
    }
  }

  /// Pauses the active trip session.
  Future<void> pauseTrip() async {
    if (!_state.isTracking) return;

    _tripTimer?.cancel();
    AdService.instance.stopTripAdSchedule();

    _state = _state.copyWith(
      tripStatus: TripStatus.paused,
      currentSpeedMs: 0.0,
      accelerationMs2: 0.0,
    );
    notifyListeners();

    await wakelockService.reset();
  }

  /// Resumes the paused trip session.
  Future<void> resumeTrip() async {
    if (!_state.isPaused) return;

    _state = _state.copyWith(tripStatus: TripStatus.running);
    notifyListeners();

    _startTripTimer();
    AdService.instance.startTripAdSchedule();

    if (settingsProvider.keepScreenAwake) {
      await wakelockService.enable();
    }
  }

  /// Stops tracking, saves the completed trip to local history, and freezes final statistics.
  Future<void> stopTrip() async {
    _tripTimer?.cancel();
    AdService.instance.stopTripAdSchedule();

    // Persist trip record if meaningful duration or distance was recorded
    if (_tripSeconds >= 3 || _distanceAccumulatorMeters >= 5.0) {
      final record = TripRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        startTime: _tripStartTime ?? DateTime.now().subtract(Duration(seconds: _tripSeconds)),
        durationSeconds: _tripSeconds,
        movingSeconds: _movingSeconds,
        distanceMeters: _distanceAccumulatorMeters,
        avgSpeedMs: _state.averageSpeedMs,
        maxSpeedMs: _maxSpeedMs,
        minAltitudeM: _minAltitudeM,
        maxAltitudeM: _maxAltitudeM,
        elevationGainM: _elevationGainM,
      );
      _tripHistory = [record, ..._tripHistory].take(50).toList();
      await settingsProvider.settingsService.saveTripHistory(_tripHistory);
    }

    _state = _state.copyWith(
      tripStatus: TripStatus.stopped,
      currentSpeedMs: 0.0,
      accelerationMs2: 0.0,
    );
    notifyListeners();

    await wakelockService.reset();
  }

  /// Clears current trip statistics after user confirmation.
  void resetTrip() {
    _tripTimer?.cancel();
    AdService.instance.stopTripAdSchedule();
    locationService.resetFilter();

    _resetAccumulators();

    _state = _state.copyWith(
      tripStatus: TripStatus.idle,
      currentSpeedMs: 0.0,
      maxSpeedMs: 0.0,
      averageSpeedMs: 0.0,
      elevationGainMeters: 0.0,
      elevationLossMeters: 0.0,
      accelerationMs2: 0.0,
      totalDistanceMeters: 0.0,
      tripDuration: Duration.zero,
      movingDuration: Duration.zero,
      routeTrail: const [],
      speedHistoryMs: const [],
      altitudeHistoryM: const [],
    );
    notifyListeners();
  }

  /// Deletes a single trip record from local history.
  Future<void> deleteTripRecord(String id) async {
    _tripHistory = _tripHistory.where((r) => r.id != id).toList();
    notifyListeners();
    await settingsProvider.settingsService.saveTripHistory(_tripHistory);
  }

  /// Clears all saved trip records.
  Future<void> clearTripHistory() async {
    _tripHistory = [];
    notifyListeners();
    await settingsProvider.settingsService.saveTripHistory(_tripHistory);
  }

  /// Starts the 1-second interval timer for trip duration and telemetry history sampling.
  void _startTripTimer() {
    _tripTimer?.cancel();
    _tripTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_state.isTracking) {
        _tripSeconds++;
        if (_state.currentSpeedMs > 0.5) {
          _movingSeconds++;
        }

        _speedHistoryMs.add(_state.currentSpeedMs);
        if (_speedHistoryMs.length > 45) {
          _speedHistoryMs.removeAt(0);
        }

        if (_state.currentAltitudeM != null && !_state.currentAltitudeM!.isNaN) {
          _altitudeHistoryM.add(_state.currentAltitudeM!);
          if (_altitudeHistoryM.length > 45) {
            _altitudeHistoryM.removeAt(0);
          }
        }

        _state = _state.copyWith(
          tripDuration: Duration(seconds: _tripSeconds),
          movingDuration: Duration(seconds: _movingSeconds),
          speedHistoryMs: List.unmodifiable(_speedHistoryMs),
          altitudeHistoryM: List.unmodifiable(_altitudeHistoryM),
        );
        notifyListeners();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (wakelockService.isEnabled) {
        wakelockService.reset();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_state.isTracking && settingsProvider.keepScreenAwake) {
        wakelockService.enable();
      }
      initGps();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tripTimer?.cancel();
    _positionSubscription?.cancel();
    AdService.instance.stopTripAdSchedule();
    wakelockService.reset();
    super.dispose();
  }
}
