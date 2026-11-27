import 'package:flutter/material.dart';
import '../utils/unit_converter.dart';

enum AppThemeMode {
  system('System', ThemeMode.system),
  light('Light', ThemeMode.light),
  dark('Dark', ThemeMode.dark);

  final String label;
  final ThemeMode mode;
  const AppThemeMode(this.label, this.mode);
}

enum GpsSmoothing {
  normal('Normal', 35.0, 0.8), // Accuracy threshold 35m, low-speed cutoff 0.8 m/s (~2.9 km/h)
  highAccuracy('High Accuracy', 20.0, 1.0); // Accuracy threshold 20m, low-speed cutoff 1.0 m/s (~3.6 km/h)

  final String label;
  final double accuracyThresholdMeters;
  final double stationaryCutoffMs;
  const GpsSmoothing(this.label, this.accuracyThresholdMeters, this.stationaryCutoffMs);
}

enum AppLanguage {
  tr('Türkçe', 'tr'),
  en('English', 'en');

  final String label;
  final String code;
  const AppLanguage(this.label, this.code);
}

enum GaugeStyle {
  analogCockpit('Analog'),
  digitalHud('Digital');

  final String label;
  const GaugeStyle(this.label);
}

/// Immutable user settings model.
class UserSettings {
  final SpeedUnit speedUnit;
  final AltitudeUnit altitudeUnit;
  final DistanceUnit distanceUnit;
  final AppThemeMode themeMode;
  final bool keepScreenAwake;
  final GpsSmoothing gpsSmoothing;
  final AppLanguage language;
  final GaugeStyle gaugeStyle;
  final int speedLimitKmh; // 0 = disabled, otherwise threshold in km/h (converted automatically if mph)
  final bool hapticAlerts;

  const UserSettings({
    this.speedUnit = SpeedUnit.kmh,
    this.altitudeUnit = AltitudeUnit.meters,
    this.distanceUnit = DistanceUnit.kilometers,
    this.themeMode = AppThemeMode.dark,
    this.keepScreenAwake = true,
    this.gpsSmoothing = GpsSmoothing.normal,
    this.language = AppLanguage.tr,
    this.gaugeStyle = GaugeStyle.analogCockpit,
    this.speedLimitKmh = 120,
    this.hapticAlerts = true,
  });

  UserSettings copyWith({
    SpeedUnit? speedUnit,
    AltitudeUnit? altitudeUnit,
    DistanceUnit? distanceUnit,
    AppThemeMode? themeMode,
    bool? keepScreenAwake,
    GpsSmoothing? gpsSmoothing,
    AppLanguage? language,
    GaugeStyle? gaugeStyle,
    int? speedLimitKmh,
    bool? hapticAlerts,
  }) {
    return UserSettings(
      speedUnit: speedUnit ?? this.speedUnit,
      altitudeUnit: altitudeUnit ?? this.altitudeUnit,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      themeMode: themeMode ?? this.themeMode,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      gpsSmoothing: gpsSmoothing ?? this.gpsSmoothing,
      language: language ?? this.language,
      gaugeStyle: gaugeStyle ?? this.gaugeStyle,
      speedLimitKmh: speedLimitKmh ?? this.speedLimitKmh,
      hapticAlerts: hapticAlerts ?? this.hapticAlerts,
    );
  }
}
