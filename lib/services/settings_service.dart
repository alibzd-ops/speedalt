import 'package:shared_preferences/shared_preferences.dart';
import '../models/trip_record.dart';
import '../models/user_settings.dart';
import '../utils/unit_converter.dart';

/// Service responsible for loading and storing user preferences and trip history locally.
class SettingsService {
  static const String _keySpeedUnit = 'speed_alt_speed_unit';
  static const String _keyAltitudeUnit = 'speed_alt_altitude_unit';
  static const String _keyDistanceUnit = 'speed_alt_distance_unit';
  static const String _keyThemeMode = 'speed_alt_theme_mode';
  static const String _keyKeepScreenAwake = 'speed_alt_keep_screen_awake';
  static const String _keyGpsSmoothing = 'speed_alt_gps_smoothing';
  static const String _keyLanguage = 'speed_alt_language';
  static const String _keyGaugeStyle = 'speed_alt_gauge_style';
  static const String _keySpeedLimitKmh = 'speed_alt_speed_limit_kmh';
  static const String _keyHapticAlerts = 'speed_alt_haptic_alerts';
  static const String _keyTripHistory = 'speed_alt_trip_history_v1';

  final SharedPreferences _prefs;

  SettingsService(this._prefs);

  /// Factory constructor to initialize with SharedPreferences instance.
  static Future<SettingsService> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsService(prefs);
  }

  /// Loads stored user settings or returns sensible defaults.
  UserSettings loadSettings() {
    final speedUnitIndex = _prefs.getInt(_keySpeedUnit);
    final altitudeUnitIndex = _prefs.getInt(_keyAltitudeUnit);
    final distanceUnitIndex = _prefs.getInt(_keyDistanceUnit);
    final themeModeIndex = _prefs.getInt(_keyThemeMode);
    final keepScreenAwake = _prefs.getBool(_keyKeepScreenAwake) ?? true;
    final gpsSmoothingIndex = _prefs.getInt(_keyGpsSmoothing);
    final languageIndex = _prefs.getInt(_keyLanguage);
    final gaugeStyleIndex = _prefs.getInt(_keyGaugeStyle);
    final speedLimitKmh = _prefs.getInt(_keySpeedLimitKmh) ?? 120;
    final hapticAlerts = _prefs.getBool(_keyHapticAlerts) ?? true;

    return UserSettings(
      speedUnit: speedUnitIndex != null && speedUnitIndex < SpeedUnit.values.length
          ? SpeedUnit.values[speedUnitIndex]
          : SpeedUnit.kmh,
      altitudeUnit: altitudeUnitIndex != null && altitudeUnitIndex < AltitudeUnit.values.length
          ? AltitudeUnit.values[altitudeUnitIndex]
          : AltitudeUnit.meters,
      distanceUnit: distanceUnitIndex != null && distanceUnitIndex < DistanceUnit.values.length
          ? DistanceUnit.values[distanceUnitIndex]
          : DistanceUnit.kilometers,
      themeMode: themeModeIndex != null && themeModeIndex < AppThemeMode.values.length
          ? AppThemeMode.values[themeModeIndex]
          : AppThemeMode.dark,
      keepScreenAwake: keepScreenAwake,
      gpsSmoothing: gpsSmoothingIndex != null && gpsSmoothingIndex < GpsSmoothing.values.length
          ? GpsSmoothing.values[gpsSmoothingIndex]
          : GpsSmoothing.normal,
      language: languageIndex != null && languageIndex < AppLanguage.values.length
          ? AppLanguage.values[languageIndex]
          : AppLanguage.tr,
      gaugeStyle: gaugeStyleIndex != null && gaugeStyleIndex < GaugeStyle.values.length
          ? GaugeStyle.values[gaugeStyleIndex]
          : GaugeStyle.analogCockpit,
      speedLimitKmh: speedLimitKmh,
      hapticAlerts: hapticAlerts,
    );
  }

  /// Saves the complete user settings object.
  Future<void> saveSettings(UserSettings settings) async {
    await Future.wait([
      _prefs.setInt(_keySpeedUnit, settings.speedUnit.index),
      _prefs.setInt(_keyAltitudeUnit, settings.altitudeUnit.index),
      _prefs.setInt(_keyDistanceUnit, settings.distanceUnit.index),
      _prefs.setInt(_keyThemeMode, settings.themeMode.index),
      _prefs.setBool(_keyKeepScreenAwake, settings.keepScreenAwake),
      _prefs.setInt(_keyGpsSmoothing, settings.gpsSmoothing.index),
      _prefs.setInt(_keyLanguage, settings.language.index),
      _prefs.setInt(_keyGaugeStyle, settings.gaugeStyle.index),
      _prefs.setInt(_keySpeedLimitKmh, settings.speedLimitKmh),
      _prefs.setBool(_keyHapticAlerts, settings.hapticAlerts),
    ]);
  }

  /// Loads stored trip records sorted newest first.
  List<TripRecord> loadTripHistory() {
    final raw = _prefs.getString(_keyTripHistory);
    return TripRecord.decodeList(raw);
  }

  /// Persists trip records list (capped at 50 most recent sessions).
  Future<void> saveTripHistory(List<TripRecord> records) async {
    final capped = records.take(50).toList();
    await _prefs.setString(_keyTripHistory, TripRecord.encodeList(capped));
  }
}
