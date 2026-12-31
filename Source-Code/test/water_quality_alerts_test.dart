import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';

import 'package:aquapet/app.dart';
import 'package:aquapet/models/parameter_log.dart';
import 'package:aquapet/services/alerts/water_quality_alert_service.dart';
import 'package:aquapet/services/storage/reading_store.dart';

void main() {
  group('WaterQualityAlertService thresholds', () {
    test('pH classifies safe, warning and dangerous values', () {
      expect(WaterQualityAlertService.phLevel(7.2), WaterAlertLevel.normal);
      expect(WaterQualityAlertService.phLevel(6.2), WaterAlertLevel.warning);
      expect(WaterQualityAlertService.phLevel(8.0), WaterAlertLevel.warning);
      expect(WaterQualityAlertService.phLevel(5.5), WaterAlertLevel.danger);
      expect(WaterQualityAlertService.phLevel(8.5), WaterAlertLevel.danger);
      expect(WaterQualityAlertService.phLevel(null), WaterAlertLevel.unknown);
    });

    test('Ammonia classifies safe, warning and dangerous values', () {
      expect(WaterQualityAlertService.ammoniaLevel(0.0), WaterAlertLevel.normal);
      expect(WaterQualityAlertService.ammoniaLevel(0.02), WaterAlertLevel.normal);
      expect(WaterQualityAlertService.ammoniaLevel(0.10), WaterAlertLevel.warning);
      expect(WaterQualityAlertService.ammoniaLevel(0.40), WaterAlertLevel.danger);
      expect(WaterQualityAlertService.ammoniaLevel(null), WaterAlertLevel.unknown);
    });

    test('Temperature classifies safe, warning and dangerous values', () {
      expect(WaterQualityAlertService.temperatureLevel(25.0), WaterAlertLevel.normal);
      expect(WaterQualityAlertService.temperatureLevel(21.0), WaterAlertLevel.warning);
      expect(WaterQualityAlertService.temperatureLevel(29.0), WaterAlertLevel.warning);
      expect(WaterQualityAlertService.temperatureLevel(18.0), WaterAlertLevel.danger);
      expect(WaterQualityAlertService.temperatureLevel(32.0), WaterAlertLevel.danger);
      expect(WaterQualityAlertService.temperatureLevel(null), WaterAlertLevel.unknown);
    });

    test('evaluate creates automatic alerts with dangerous ones first', () {
      final log = ParameterLog(
        id: 'test',
        tankId: 'demo-tank',
        loggedAt: DateTime(2026, 12, 31, 12),
        ph: 5.5,
        ammoniaPpm: 0.0,
        temperatureC: 29.0,
      );
      final alerts = WaterQualityAlertService.evaluate(log);
      expect(alerts.map((a) => a.parameter), ['pH', 'Temperature']);
      expect(alerts.first.level, WaterAlertLevel.danger);
      expect(alerts.last.level, WaterAlertLevel.warning);
      expect(WaterQualityAlertService.qualityLabel(log), 'Danger');
      expect(WaterQualityAlertService.evaluate(null), isEmpty);
    });
  });

  testWidgets('Dashboard highlights dangerous pH, ammonia and temperature readings', (tester) async {
    tester.view.physicalSize = const Size(1400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    ReadingStore.instance.add(
      ParameterLog(
        id: 'danger-test',
        tankId: 'demo-tank',
        loggedAt: DateTime(2026, 12, 31, 12),
        ph: 5.4,
        ammoniaPpm: 0.6,
        temperatureC: 33.0,
      ),
    );

    await tester.pumpWidget(const AquapetApp());
    await tester.pumpAndSettle();

    expect(find.text('Dangerous pH level'), findsOneWidget);
    expect(find.text('Dangerous ammonia level'), findsOneWidget);
    expect(find.text('Dangerous water temperature'), findsOneWidget);
    expect(find.text('Dangerous reading detected — check alerts below.'), findsOneWidget);
    expect(find.text('Danger'), findsWidgets);
    expect(find.text('5.40'), findsOneWidget);
    expect(find.text('0.60 ppm'), findsOneWidget);
    expect(find.text('33.0 °C'), findsOneWidget);
  });
}
