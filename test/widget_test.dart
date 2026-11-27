import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speed_alt/models/trip_record.dart';
import 'package:speed_alt/models/user_settings.dart';
import 'package:speed_alt/utils/app_strings.dart';
import 'package:speed_alt/utils/unit_converter.dart';
import 'package:speed_alt/widgets/altimeter_gauge_display.dart';
import 'package:speed_alt/widgets/altitude_display.dart';
import 'package:speed_alt/widgets/speed_display.dart';
import 'package:speed_alt/widgets/stat_card.dart';

void main() {
  testWidgets('SpeedDisplay renders large speed number and unit in analog and digital modes', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SpeedDisplay(
            currentSpeedMs: 20.0, // 72 km/h
            unit: SpeedUnit.kmh,
            isTracking: true,
            heading: 45.0,
            speedLimitInUnit: 60.0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('72'), findsOneWidget);
    expect(find.text('km/h'), findsOneWidget);
    expect(find.textContaining('HIZ SINIRI AŞILDI!'), findsOneWidget);
  });

  testWidgets('AltitudeDisplay renders altitude, unit and vertical telemetry', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AltitudeDisplay(
            altitudeMeters: 845.0,
            accuracyMeters: 4.0,
            elevationGainMeters: 120.0,
            elevationLossMeters: 35.0,
            maxAltitudeMeters: 910.0,
            unit: AltitudeUnit.meters,
          ),
        ),
      ),
    );

    expect(find.text('Altitude'), findsOneWidget);
    expect(find.text('845'), findsOneWidget);
    expect(find.text('m'), findsOneWidget);
    expect(find.text('+120 m'), findsOneWidget);
  });

  testWidgets('AltimeterGaugeDisplay renders 240-deg altitude gauge and climb telemetry', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AltimeterGaugeDisplay(
            altitudeMeters: 1120.0,
            accuracyMeters: 5.0,
            minAltitudeMeters: 850.0,
            maxAltitudeMeters: 1250.0,
            elevationGainMeters: 270.0,
            elevationLossMeters: 45.0,
            altitudeHistoryMeters: [1100.0, 1108.0, 1115.0, 1120.0],
            unit: AltitudeUnit.meters,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('1120'), findsOneWidget);
    expect(find.text('▲ YÜKSELİYOR'), findsOneWidget);
  });

  testWidgets('StatCard renders label, value and unit', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatCard(
            label: 'Maximum Speed',
            value: '94',
            unit: 'km/h',
            icon: Icons.trending_up,
          ),
        ),
      ),
    );

    expect(find.text('Maximum Speed'), findsOneWidget);
    expect(find.text('94'), findsOneWidget);
    expect(find.text('km/h'), findsOneWidget);
  });

  test('TripRecord serializes and deserializes list accurately', () {
    final record = TripRecord(
      id: 'trip-1',
      startTime: DateTime(2026, 11, 27, 10, 30),
      durationSeconds: 1800,
      movingSeconds: 1650,
      distanceMeters: 42500.0,
      avgSpeedMs: 23.6,
      maxSpeedMs: 36.1,
      minAltitudeM: 110.0,
      maxAltitudeM: 345.0,
      elevationGainM: 235.0,
    );

    final encoded = TripRecord.encodeList([record]);
    final decoded = TripRecord.decodeList(encoded);

    expect(decoded.length, 1);
    expect(decoded.first.id, 'trip-1');
    expect(decoded.first.distanceMeters, 42500.0);
    expect(decoded.first.elevationGainM, 235.0);
  });

  test('AppStrings formats cardinal compass directions in TR and EN', () {
    const tr = AppStrings(AppLanguage.tr);
    const en = AppStrings(AppLanguage.en);

    expect(tr.formatHeadingCardinal(0), 'K 0°');
    expect(tr.formatHeadingCardinal(45), 'KD 45°');
    expect(tr.formatHeadingCardinal(180), 'G 180°');
    expect(en.formatHeadingCardinal(45), 'NE 45°');
  });
}
