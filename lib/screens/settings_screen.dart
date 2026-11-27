import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_settings.dart';
import '../providers/settings_provider.dart';
import '../utils/unit_converter.dart';
import 'about_screen.dart';

/// The Settings screen allowing unit customization, cockpit gauge style, speed limit warning, language, theme, wakelock, and GPS filters.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const List<int> _speedLimitPresetsKmh = [0, 50, 70, 82, 90, 110, 120, 130, 140];

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final settings = settingsProvider.settings;
    final s = settingsProvider.strings;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Section 1: Cockpit, Speed Limit & Display
          _buildSectionHeader(s.sectionCockpit),
          Card(
            child: Column(
              children: [
                // Language Selector (Türkçe / English)
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(s.languageTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: SegmentedButton<AppLanguage>(
                    segments: const [
                      ButtonSegment(value: AppLanguage.tr, label: Text('TR')),
                      ButtonSegment(value: AppLanguage.en, label: Text('EN')),
                    ],
                    selected: {settings.language},
                    onSelectionChanged: (selected) {
                      settingsProvider.setLanguage(selected.first);
                    },
                  ),
                ),
                const Divider(height: 1),

                // Gauge Style Selector (Analog Dial / Digital HUD)
                ListTile(
                  leading: const Icon(Icons.speed_rounded),
                  title: Text(s.gaugeStyleTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: SegmentedButton<GaugeStyle>(
                    segments: [
                      ButtonSegment(value: GaugeStyle.analogCockpit, label: Text(s.gaugeAnalog)),
                      ButtonSegment(value: GaugeStyle.digitalHud, label: Text(s.gaugeDigital)),
                    ],
                    selected: {settings.gaugeStyle},
                    onSelectionChanged: (selected) {
                      settingsProvider.setGaugeStyle(selected.first);
                    },
                  ),
                ),
                const Divider(height: 1),

                // Speed Limit Warning Presets
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.notification_important_outlined),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              s.speedLimitTitle,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _speedLimitPresetsKmh.map((presetKmh) {
                          final isSelected = settings.speedLimitKmh == presetKmh;
                          String label;
                          if (presetKmh == 0) {
                            label = s.speedLimitOff;
                          } else if (settings.speedUnit == SpeedUnit.kmh) {
                            label = '$presetKmh km/h';
                          } else {
                            final mph = UnitConverter.kmToMiles(presetKmh.toDouble()).round();
                            label = '$mph mph';
                          }
                          return ChoiceChip(
                            label: Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (_) => settingsProvider.setSpeedLimitKmh(presetKmh),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                // Haptic Speed Limit Alert
                SwitchListTile(
                  secondary: const Icon(Icons.vibration_rounded),
                  title: Text(s.hapticAlertTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    s.hapticAlertSubtitle,
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: settings.hapticAlerts,
                  onChanged: (val) => settingsProvider.setHapticAlerts(val),
                ),
                const Divider(height: 1),

                // Theme Mode
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(s.themeTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: SegmentedButton<AppThemeMode>(
                    segments: [
                      ButtonSegment(value: AppThemeMode.system, label: Text(s.themeSystem)),
                      ButtonSegment(value: AppThemeMode.light, label: Text(s.themeLight)),
                      ButtonSegment(value: AppThemeMode.dark, label: Text(s.themeDark)),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (selected) {
                      settingsProvider.setThemeMode(selected.first);
                    },
                  ),
                ),
                const Divider(height: 1),

                // Keep Screen Awake
                SwitchListTile(
                  secondary: const Icon(Icons.screen_lock_portrait_rounded),
                  title: Text(s.keepAwakeTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    s.keepAwakeSubtitle,
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: settings.keepScreenAwake,
                  onChanged: (val) {
                    settingsProvider.setKeepScreenAwake(val);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Section 2: Measurement Units
          _buildSectionHeader(s.sectionUnits),
          Card(
            child: Column(
              children: [
                // Speed Unit
                ListTile(
                  leading: const Icon(Icons.speed_rounded),
                  title: Text(s.speedUnitTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: SegmentedButton<SpeedUnit>(
                    segments: const [
                      ButtonSegment(value: SpeedUnit.kmh, label: Text('km/h')),
                      ButtonSegment(value: SpeedUnit.mph, label: Text('mph')),
                    ],
                    selected: {settings.speedUnit},
                    onSelectionChanged: (selected) {
                      settingsProvider.setSpeedUnit(selected.first);
                    },
                  ),
                ),
                const Divider(height: 1),

                // Altitude Unit
                ListTile(
                  leading: const Icon(Icons.terrain_rounded),
                  title: Text(s.altitudeUnitTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: SegmentedButton<AltitudeUnit>(
                    segments: [
                      ButtonSegment(value: AltitudeUnit.meters, label: Text(s.metersLabel)),
                      ButtonSegment(value: AltitudeUnit.feet, label: Text(s.feetLabel)),
                    ],
                    selected: {settings.altitudeUnit},
                    onSelectionChanged: (selected) {
                      settingsProvider.setAltitudeUnit(selected.first);
                    },
                  ),
                ),
                const Divider(height: 1),

                // Distance Unit
                ListTile(
                  leading: const Icon(Icons.route_rounded),
                  title: Text(s.distanceUnitTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: SegmentedButton<DistanceUnit>(
                    segments: const [
                      ButtonSegment(value: DistanceUnit.kilometers, label: Text('km')),
                      ButtonSegment(value: DistanceUnit.miles, label: Text('mi')),
                    ],
                    selected: {settings.distanceUnit},
                    onSelectionChanged: (selected) {
                      settingsProvider.setDistanceUnit(selected.first);
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: GPS Accuracy & Signal Filtering
          _buildSectionHeader(s.sectionGps),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: Text(s.gpsSmoothingTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    settings.gpsSmoothing == GpsSmoothing.normal
                        ? s.gpsSmoothingNormalSub
                        : s.gpsSmoothingHighSub,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: SegmentedButton<GpsSmoothing>(
                    segments: [
                      ButtonSegment(value: GpsSmoothing.normal, label: Text(s.gpsSmoothingNormal)),
                      ButtonSegment(value: GpsSmoothing.highAccuracy, label: Text(s.gpsSmoothingHigh)),
                    ],
                    selected: {settings.gpsSmoothing},
                    onSelectionChanged: (selected) {
                      settingsProvider.setGpsSmoothing(selected.first);
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Section 4: Information
          _buildSectionHeader(s.navAbout.toUpperCase()),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(s.appTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                );
              },
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF64748B),
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}
