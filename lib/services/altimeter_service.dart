import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

enum AltimeterSourceType {
  gps('GPS 3D'),
  terrainDem('DEM / GPS'),
  barometer('Barometer');

  final String label;
  const AltimeterSourceType(this.label);
}

/// Reading model produced by an altimeter source.
class AltimeterReading {
  final double altitudeMeters;
  final double? accuracyMeters;
  final AltimeterSourceType sourceType;

  const AltimeterReading({
    required this.altitudeMeters,
    this.accuracyMeters,
    required this.sourceType,
  });
}

/// Pluggable interface for altimeter sources.
abstract class IAltimeterSource {
  AltimeterSourceType get type;
  bool get isAvailable;
  AltimeterReading? processPosition(Position position);
}

/// Primary GPS-based altimeter source with exponential smoothing for vertical stability.
class GpsAltimeterSource implements IAltimeterSource {
  double? _smoothedAltitudeM;

  @override
  AltimeterSourceType get type => AltimeterSourceType.gps;

  @override
  bool get isAvailable => true;

  void reset() {
    _smoothedAltitudeM = null;
  }

  @override
  AltimeterReading? processPosition(Position position) {
    final alt = position.altitude;
    if (alt.isNaN || alt.isInfinite) return null;

    // Many 2D fixes (especially on web or initial cell/Wi-Fi lock) return exactly 0.0
    // with 0.0 altitudeAccuracy when 3D satellite lock isn't active yet.
    if (alt == 0.0 && position.altitudeAccuracy <= 0.0) {
      return null;
    }

    if (_smoothedAltitudeM == null) {
      _smoothedAltitudeM = alt;
    } else {
      // Smooth vertical GPS jitter using weighted EMA
      final alpha = (position.altitudeAccuracy > 0 && position.altitudeAccuracy <= 15.0)
          ? 0.45
          : 0.25;
      _smoothedAltitudeM = (_smoothedAltitudeM! * (1.0 - alpha)) + (alt * alpha);
    }

    return AltimeterReading(
      altitudeMeters: _smoothedAltitudeM!,
      accuracyMeters: position.altitudeAccuracy > 0 ? position.altitudeAccuracy : null,
      sourceType: AltimeterSourceType.gps,
    );
  }
}

/// Coordinator service managing real 3D GPS altitude and real-world terrain elevation fallback for 2D fixes.
class AltimeterService {
  final IAltimeterSource _primarySource;
  final IAltimeterSource? _secondarySource;

  double? _cachedDemAltitudeM;
  double? _lastDemLat;
  double? _lastDemLng;
  bool _isFetchingDem = false;

  AltimeterService({
    IAltimeterSource? primarySource,
    this._secondarySource,
  }) : _primarySource = primarySource ?? GpsAltimeterSource();

  /// Retrieves an altitude reading from 3D GPS satellites, or falls back to cached real terrain elevation on 2D fixes.
  AltimeterReading? getReading(Position position) {
    if (_secondarySource != null && _secondarySource.isAvailable) {
      final reading = _secondarySource.processPosition(position);
      if (reading != null) return reading;
    }

    final primary = _primarySource.processPosition(position);
    if (primary != null) {
      return primary;
    }

    if (_cachedDemAltitudeM != null) {
      return AltimeterReading(
        altitudeMeters: _cachedDemAltitudeM!,
        accuracyMeters: 8.0,
        sourceType: AltimeterSourceType.terrainDem,
      );
    }
    return null;
  }

  /// Queries real-world SRTM Digital Elevation Model when the device only has a 2D location fix (altitude == 0).
  Future<double?> fetchTerrainElevationIfNeeded(double lat, double lng) async {
    if (_isFetchingDem) return _cachedDemAltitudeM;

    if (_lastDemLat != null && _lastDemLng != null && _cachedDemAltitudeM != null) {
      final dLat = (lat - _lastDemLat!).abs();
      final dLng = (lng - _lastDemLng!).abs();
      // Reuse elevation if moved less than ~150m
      if (dLat < 0.0015 && dLng < 0.0015) {
        return _cachedDemAltitudeM;
      }
    }

    _isFetchingDem = true;
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/elevation?latitude=${lat.toStringAsFixed(5)}&longitude=${lng.toStringAsFixed(5)}',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final elevations = data['elevation'] as List<dynamic>?;
        if (elevations != null && elevations.isNotEmpty) {
          final elev = (elevations.first as num?)?.toDouble();
          if (elev != null && !elev.isNaN) {
            _cachedDemAltitudeM = elev;
            _lastDemLat = lat;
            _lastDemLng = lng;
            return elev;
          }
        }
      }
    } catch (e) {
      debugPrint('[AltimeterService] Terrain elevation lookup skipped: $e');
    } finally {
      _isFetchingDem = false;
    }
    return _cachedDemAltitudeM;
  }
}
