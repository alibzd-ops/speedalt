import 'package:flutter/material.dart';
import '../models/user_settings.dart';
import '../services/settings_service.dart';
import '../utils/app_strings.dart';
import '../utils/unit_converter.dart';

/// Provider managing application settings, language, gauge style, speed limit, and theme state.
class SettingsProvider with ChangeNotifier {
  final SettingsService _settingsService;
  late UserSettings _settings;

  SettingsProvider(this._settingsService) {
    _settings = _settingsService.loadSettings();
  }

  SettingsService get settingsService => _settingsService;
  UserSettings get settings => _settings;
  SpeedUnit get speedUnit => _settings.speedUnit;
  AltitudeUnit get altitudeUnit => _settings.altitudeUnit;
  DistanceUnit get distanceUnit => _settings.distanceUnit;
  AppThemeMode get themeMode => _settings.themeMode;
  bool get keepScreenAwake => _settings.keepScreenAwake;
  GpsSmoothing get gpsSmoothing => _settings.gpsSmoothing;
  AppLanguage get language => _settings.language;
  GaugeStyle get gaugeStyle => _settings.gaugeStyle;
  int get speedLimitKmh => _settings.speedLimitKmh;
  bool get hapticAlerts => _settings.hapticAlerts;

  AppStrings get strings => AppStrings(_settings.language);

  ThemeMode get flutterThemeMode => _settings.themeMode.mode;

  /// Returns the active speed limit converted into the user's selected speed unit (or null if disabled).
  double? get activeSpeedLimitInSelectedUnit {
    if (_settings.speedLimitKmh <= 0) return null;
    if (_settings.speedUnit == SpeedUnit.kmh) {
      return _settings.speedLimitKmh.toDouble();
    }
    return UnitConverter.kmToMiles(_settings.speedLimitKmh.toDouble()).roundToDouble();
  }

  void updateSettings(UserSettings newSettings) {
    _settings = newSettings;
    notifyListeners();
    _settingsService.saveSettings(_settings);
  }

  void setSpeedUnit(SpeedUnit unit) {
    updateSettings(_settings.copyWith(speedUnit: unit));
  }

  void setAltitudeUnit(AltitudeUnit unit) {
    updateSettings(_settings.copyWith(altitudeUnit: unit));
  }

  void setDistanceUnit(DistanceUnit unit) {
    updateSettings(_settings.copyWith(distanceUnit: unit));
  }

  void setThemeMode(AppThemeMode mode) {
    updateSettings(_settings.copyWith(themeMode: mode));
  }

  void setKeepScreenAwake(bool keepAwake) {
    updateSettings(_settings.copyWith(keepScreenAwake: keepAwake));
  }

  void setGpsSmoothing(GpsSmoothing smoothing) {
    updateSettings(_settings.copyWith(gpsSmoothing: smoothing));
  }

  void setLanguage(AppLanguage language) {
    updateSettings(_settings.copyWith(language: language));
  }

  void setGaugeStyle(GaugeStyle style) {
    updateSettings(_settings.copyWith(gaugeStyle: style));
  }

  void setSpeedLimitKmh(int limitKmh) {
    updateSettings(_settings.copyWith(speedLimitKmh: limitKmh));
  }

  void setHapticAlerts(bool enabled) {
    updateSettings(_settings.copyWith(hapticAlerts: enabled));
  }
}
