import 'dart:convert';

/// Represents a completed real GPS trip saved in local history.
class TripRecord {
  final String id;
  final DateTime startTime;
  final int durationSeconds;
  final int movingSeconds;
  final double distanceMeters;
  final double avgSpeedMs;
  final double maxSpeedMs;
  final double? minAltitudeM;
  final double? maxAltitudeM;
  final double elevationGainM;

  const TripRecord({
    required this.id,
    required this.startTime,
    required this.durationSeconds,
    required this.movingSeconds,
    required this.distanceMeters,
    required this.avgSpeedMs,
    required this.maxSpeedMs,
    this.minAltitudeM,
    this.maxAltitudeM,
    this.elevationGainM = 0.0,
  });

  Duration get duration => Duration(seconds: durationSeconds);
  Duration get movingDuration => Duration(seconds: movingSeconds);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'durationSeconds': durationSeconds,
      'movingSeconds': movingSeconds,
      'distanceMeters': distanceMeters,
      'avgSpeedMs': avgSpeedMs,
      'maxSpeedMs': maxSpeedMs,
      'minAltitudeM': minAltitudeM,
      'maxAltitudeM': maxAltitudeM,
      'elevationGainM': elevationGainM,
    };
  }

  factory TripRecord.fromJson(Map<String, dynamic> json) {
    return TripRecord(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: DateTime.tryParse(json['startTime'] as String? ?? '') ?? DateTime.now(),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      movingSeconds: (json['movingSeconds'] as num?)?.toInt() ?? 0,
      distanceMeters: (json['distanceMeters'] as num?)?.toDouble() ?? 0.0,
      avgSpeedMs: (json['avgSpeedMs'] as num?)?.toDouble() ?? 0.0,
      maxSpeedMs: (json['maxSpeedMs'] as num?)?.toDouble() ?? 0.0,
      minAltitudeM: (json['minAltitudeM'] as num?)?.toDouble(),
      maxAltitudeM: (json['maxAltitudeM'] as num?)?.toDouble(),
      elevationGainM: (json['elevationGainM'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static String encodeList(List<TripRecord> records) {
    return jsonEncode(records.map((r) => r.toJson()).toList());
  }

  static List<TripRecord> decodeList(String? rawJson) {
    if (rawJson == null || rawJson.isEmpty) return [];
    try {
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(TripRecord.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
