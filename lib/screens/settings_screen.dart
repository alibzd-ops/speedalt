import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_settings.dart';
import '../providers/settings_provider.dart';
import '../utils/unit_converter.dart';
import 'about_screen.dart';

/// The Settings screen with fixed-geometry segmented controls and 3x3 speed-limit grid.
/// Prevents any text crushing (like "Tema" wrapping vertically) or layout shifts when options are toggled.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const List<int> _speedLimitPresetsKmh = [0, 50, 70, 82, 90, 110, 120, 130, 140];

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final settings = settingsProvider.settings;
    final s = settingsProvider.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                // 1. Language Selector (Türkçe / English)
                _buildFullWidthSelectorTile<AppLanguage>(
                  isDark: isDark,
                  icon: Icons.language_rounded,
                  title: s.languageTitle,
                  selectedValue: settings.language,
                  options: const [
                    _SegmentOption(AppLanguage.tr, 'Türkçe (TR)'),
                    _SegmentOption(AppLanguage.en, 'English (EN)'),
                  ],
                  onChanged: (val) => settingsProvider.setLanguage(val),
                ),
                const Divider(height: 1),

                // 2. Gauge Style Selector (Analog Dial / Digital HUD)
                _buildFullWidthSelectorTile<GaugeStyle>(
                  isDark: isDark,
                  icon: Icons.speed_rounded,
                  title: s.gaugeStyleTitle,
                  selectedValue: settings.gaugeStyle,
                  options: [
                    _SegmentOption(GaugeStyle.analogCockpit, s.gaugeAnalog),
                    _SegmentOption(GaugeStyle.digitalHud, s.gaugeDigital),
                  ],
                  onChanged: (val) => settingsProvider.setGaugeStyle(val),
                ),
                const Divider(height: 1),

                // 3. Theme Mode Selector (Sistem / Açık / Koyu) — Full width below title so "Tema" never wraps!
                _buildFullWidthSelectorTile<AppThemeMode>(
                  isDark: isDark,
                  icon: Icons.palette_outlined,
                  title: s.themeTitle,
                  selectedValue: settings.themeMode,
                  options: [
                    _SegmentOption(AppThemeMode.system, s.themeSystem),
                    _SegmentOption(AppThemeMode.light, s.themeLight),
                    _SegmentOption(AppThemeMode.dark, s.themeDark),
                  ],
                  onChanged: (val) => settingsProvider.setThemeMode(val),
                ),
                const Divider(height: 1),

                // 4. Speed Limit Warning Presets — Fixed 3x3 Equal-Width Grid (Zero layout shift when selected!)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notification_important_outlined,
                            size: 22,
                            color: isDark ? const Color(0xFF00E5FF) : const Color(0xFF0284C7),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              s.speedLimitTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildFixedSpeedLimitGrid(
                        isDark: isDark,
                        selectedLimitKmh: settings.speedLimitKmh,
                        speedUnit: settings.speedUnit,
                        offLabel: s.speedLimitOff,
                        onSelect: (limit) => settingsProvider.setSpeedLimitKmh(limit),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                // 5. Haptic Speed Limit Alert
                SwitchListTile(
                  secondary: const Icon(Icons.vibration_rounded),
                  title: Text(
                    s.hapticAlertTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    s.hapticAlertSubtitle,
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: settings.hapticAlerts,
                  onChanged: (val) => settingsProvider.setHapticAlerts(val),
                ),
                const Divider(height: 1),

                // 6. Keep Screen Awake
                SwitchListTile(
                  secondary: const Icon(Icons.screen_lock_portrait_rounded),
                  title: Text(
                    s.keepAwakeTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    s.keepAwakeSubtitle,
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: settings.keepScreenAwake,
                  onChanged: (val) => settingsProvider.setKeepScreenAwake(val),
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
                _buildFullWidthSelectorTile<SpeedUnit>(
                  isDark: isDark,
                  icon: Icons.speed_rounded,
                  title: s.speedUnitTitle,
                  selectedValue: settings.speedUnit,
                  options: const [
                    _SegmentOption(SpeedUnit.kmh, 'km/h'),
                    _SegmentOption(SpeedUnit.mph, 'mph'),
                  ],
                  onChanged: (val) => settingsProvider.setSpeedUnit(val),
                ),
                const Divider(height: 1),

                // Altitude Unit
                _buildFullWidthSelectorTile<AltitudeUnit>(
                  isDark: isDark,
                  icon: Icons.terrain_rounded,
                  title: s.altitudeUnitTitle,
                  selectedValue: settings.altitudeUnit,
                  options: [
                    _SegmentOption(AltitudeUnit.meters, '${s.metersLabel} (m)'),
                    _SegmentOption(AltitudeUnit.feet, '${s.feetLabel} (ft)'),
                  ],
                  onChanged: (val) => settingsProvider.setAltitudeUnit(val),
                ),
                const Divider(height: 1),

                // Distance Unit
                _buildFullWidthSelectorTile<DistanceUnit>(
                  isDark: isDark,
                  icon: Icons.route_rounded,
                  title: s.distanceUnitTitle,
                  selectedValue: settings.distanceUnit,
                  options: const [
                    _SegmentOption(DistanceUnit.kilometers, 'km'),
                    _SegmentOption(DistanceUnit.miles, 'mi'),
                  ],
                  onChanged: (val) => settingsProvider.setDistanceUnit(val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: GPS Accuracy & Signal Filtering
          _buildSectionHeader(s.sectionGps),
          Card(
            child: _buildFullWidthSelectorTile<GpsSmoothing>(
              isDark: isDark,
              icon: Icons.tune_rounded,
              title: s.gpsSmoothingTitle,
              subtitle: settings.gpsSmoothing == GpsSmoothing.normal
                  ? s.gpsSmoothingNormalSub
                  : s.gpsSmoothingHighSub,
              selectedValue: settings.gpsSmoothing,
              options: [
                _SegmentOption(GpsSmoothing.normal, s.gpsSmoothingNormal),
                _SegmentOption(GpsSmoothing.highAccuracy, s.gpsSmoothingHigh),
              ],
              onChanged: (val) => settingsProvider.setGpsSmoothing(val),
            ),
          ),

          const SizedBox(height: 20),

          // Section 4: Information
          _buildSectionHeader(s.navAbout.toUpperCase()),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(
                s.appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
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

  /// Renders a setting row where the title has 100% horizontal space and the selector below it
  /// uses equal-width Expanded cells with fixed 38px height (zero layout shift on tap!).
  Widget _buildFullWidthSelectorTile<T>({
    required bool isDark,
    required IconData icon,
    required String title,
    String? subtitle,
    required T selectedValue,
    required List<_SegmentOption<T>> options,
    required ValueChanged<T> onChanged,
  }) {
    final accentColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF0284C7);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 22, color: accentColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 34),
              child: SizedBox(
                height: 18,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            height: 40,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0D1117) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade300,
              ),
            ),
            child: Row(
              children: options.map((opt) {
                final isSelected = opt.value == selectedValue;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(opt.value),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark
                                ? accentColor.withValues(alpha: 0.22)
                                : accentColor)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: isSelected
                              ? (isDark ? accentColor.withValues(alpha: 0.6) : accentColor)
                              : Colors.transparent,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        opt.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected
                              ? (isDark ? Colors.white : Colors.white)
                              : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569)),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Fixed 3x3 grid for the 9 speed limit presets so selecting an item never alters chip widths or row count.
  Widget _buildFixedSpeedLimitGrid({
    required bool isDark,
    required int selectedLimitKmh,
    required SpeedUnit speedUnit,
    required String offLabel,
    required ValueChanged<int> onSelect,
  }) {
    final accentColor = isDark ? const Color(0xFF00E5FF) : const Color(0xFF0284C7);
    final rows = <Widget>[];

    for (int r = 0; r < 3; r++) {
      final rowItems = _speedLimitPresetsKmh.sublist(r * 3, (r + 1) * 3);
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: r < 2 ? 8.0 : 0.0),
          child: SizedBox(
            height: 38,
            child: Row(
              children: [
                for (int c = 0; c < rowItems.length; c++) ...[
                  if (c > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final presetKmh = rowItems[c];
                        final isSelected = selectedLimitKmh == presetKmh;
                        final String label;
                        if (presetKmh == 0) {
                          label = offLabel;
                        } else if (speedUnit == SpeedUnit.kmh) {
                          label = '$presetKmh km/h';
                        } else {
                          final mph = UnitConverter.kmToMiles(presetKmh.toDouble()).round();
                          label = '$mph mph';
                        }

                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onSelect(presetKmh),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (isDark
                                      ? accentColor.withValues(alpha: 0.22)
                                      : accentColor)
                                  : (isDark ? const Color(0xFF0D1117) : const Color(0xFFF1F5F9)),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? accentColor
                                    : (isDark ? Colors.white12 : Colors.grey.shade300),
                                width: isSelected ? 1.4 : 1.0,
                              ),
                            ),
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF334155)),
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Column(children: rows);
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

class _SegmentOption<T> {
  final T value;
  final String label;
  const _SegmentOption(this.value, this.label);
}
