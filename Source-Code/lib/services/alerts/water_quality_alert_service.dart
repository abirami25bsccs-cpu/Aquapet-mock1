import '../../models/parameter_log.dart';

enum WaterAlertLevel { normal, warning, danger, unknown }

extension WaterAlertLevelLabel on WaterAlertLevel {
  String get label {
    switch (this) {
      case WaterAlertLevel.normal:
        return 'Normal';
      case WaterAlertLevel.warning:
        return 'Check';
      case WaterAlertLevel.danger:
        return 'Danger';
      case WaterAlertLevel.unknown:
        return 'No data';
    }
  }
}

class WaterQualityAlert {
  const WaterQualityAlert({
    required this.parameter,
    required this.title,
    required this.detail,
    required this.level,
  });

  final String parameter;
  final String title;
  final String detail;
  final WaterAlertLevel level;
}

class WaterParameterStatus {
  const WaterParameterStatus({
    required this.label,
    required this.value,
    required this.level,
    required this.safeRange,
  });

  final String label;
  final String value;
  final WaterAlertLevel level;
  final String safeRange;
}

/// Rule-based water quality checks for a freshwater community aquarium.
/// Safe ranges match assets/data/safe_ranges.json (with a small practical pH/ammonia tolerance).
class WaterQualityAlertService {
  const WaterQualityAlertService._();

  static const double phSafeMin = 6.5;
  static const double phSafeMax = 7.8;
  static const double phWarnMin = 6.0;
  static const double phWarnMax = 8.2;

  static const double ammoniaSafeMax = 0.02;
  static const double ammoniaWarnMax = 0.25;

  static const double tempSafeMin = 22.0;
  static const double tempSafeMax = 28.0;
  static const double tempWarnMin = 20.0;
  static const double tempWarnMax = 30.0;

  static const String phRangeText = '$phSafeMin–$phSafeMax pH';
  static const String ammoniaRangeText = '0–$ammoniaSafeMax ppm';
  static const String tempRangeText = '22–28 °C';

  static WaterAlertLevel phLevel(double? value) {
    if (value == null) return WaterAlertLevel.unknown;
    if (value < phWarnMin || value > phWarnMax) return WaterAlertLevel.danger;
    if (value < phSafeMin || value > phSafeMax) return WaterAlertLevel.warning;
    return WaterAlertLevel.normal;
  }

  static WaterAlertLevel ammoniaLevel(double? value) {
    if (value == null) return WaterAlertLevel.unknown;
    if (value < 0 || value > ammoniaWarnMax) return WaterAlertLevel.danger;
    if (value > ammoniaSafeMax) return WaterAlertLevel.warning;
    return WaterAlertLevel.normal;
  }

  static WaterAlertLevel temperatureLevel(double? value) {
    if (value == null) return WaterAlertLevel.unknown;
    if (value < tempWarnMin || value > tempWarnMax) return WaterAlertLevel.danger;
    if (value < tempSafeMin || value > tempSafeMax) return WaterAlertLevel.warning;
    return WaterAlertLevel.normal;
  }

  static List<WaterParameterStatus> statuses(ParameterLog? log) {
    return [
      WaterParameterStatus(
        label: 'Temp',
        value: log?.temperatureC == null ? '--' : '${log!.temperatureC!.toStringAsFixed(1)} °C',
        level: temperatureLevel(log?.temperatureC),
        safeRange: tempRangeText,
      ),
      WaterParameterStatus(
        label: 'pH',
        value: log?.ph == null ? '--' : log!.ph!.toStringAsFixed(2),
        level: phLevel(log?.ph),
        safeRange: phRangeText,
      ),
      WaterParameterStatus(
        label: 'Ammonia',
        value: log?.ammoniaPpm == null ? '--' : '${log!.ammoniaPpm!.toStringAsFixed(2)} ppm',
        level: ammoniaLevel(log?.ammoniaPpm),
        safeRange: ammoniaRangeText,
      ),
    ];
  }

  /// Returns automatic alerts for any pH, ammonia, or temperature reading
  /// outside the safe range, with dangerous alerts first.
  static List<WaterQualityAlert> evaluate(ParameterLog? log) {
    if (log == null) return const [];
    final alerts = <WaterQualityAlert>[];

    final ph = log.ph;
    final phLevelValue = phLevel(ph);
    if (ph != null && phLevelValue != WaterAlertLevel.normal) {
      final danger = phLevelValue == WaterAlertLevel.danger;
      alerts.add(
        WaterQualityAlert(
          parameter: 'pH',
          title: danger ? 'Dangerous pH level' : 'pH outside safe range',
          detail: 'pH ${ph.toStringAsFixed(2)} is ${ph < phSafeMin ? 'too low' : 'too high'}. '
              'Safe range: $phRangeText. Adjust gradually and retest.',
          level: phLevelValue,
        ),
      );
    }

    final ammonia = log.ammoniaPpm;
    final ammoniaLevelValue = ammoniaLevel(ammonia);
    if (ammonia != null && ammoniaLevelValue != WaterAlertLevel.normal) {
      final danger = ammoniaLevelValue == WaterAlertLevel.danger;
      alerts.add(
        WaterQualityAlert(
          parameter: 'Ammonia',
          title: danger ? 'Dangerous ammonia level' : 'Ammonia above safe range',
          detail: 'Ammonia ${ammonia.toStringAsFixed(2)} ppm is toxic to fish. '
              'Safe range: $ammoniaRangeText. Do a partial water change and retest.',
          level: ammoniaLevelValue,
        ),
      );
    }

    final temp = log.temperatureC;
    final tempLevelValue = temperatureLevel(temp);
    if (temp != null && tempLevelValue != WaterAlertLevel.normal) {
      final danger = tempLevelValue == WaterAlertLevel.danger;
      alerts.add(
        WaterQualityAlert(
          parameter: 'Temperature',
          title: danger ? 'Dangerous water temperature' : 'Temperature outside safe range',
          detail: '${temp.toStringAsFixed(1)} °C is ${temp < tempSafeMin ? 'too cold' : 'too warm'}. '
              'Safe range: $tempRangeText. Check the heater or cooler.',
          level: tempLevelValue,
        ),
      );
    }

    alerts.sort((a, b) => (b.level == WaterAlertLevel.danger ? 1 : 0) - (a.level == WaterAlertLevel.danger ? 1 : 0));
    return alerts;
  }

  static WaterAlertLevel overallLevel(ParameterLog? log) {
    if (log == null) return WaterAlertLevel.unknown;
    final levels = [
      phLevel(log.ph),
      ammoniaLevel(log.ammoniaPpm),
      temperatureLevel(log.temperatureC),
    ];
    if (levels.contains(WaterAlertLevel.danger)) return WaterAlertLevel.danger;
    if (levels.contains(WaterAlertLevel.warning)) return WaterAlertLevel.warning;
    if (levels.contains(WaterAlertLevel.unknown)) return WaterAlertLevel.unknown;
    return WaterAlertLevel.normal;
  }

  static String qualityLabel(ParameterLog? log) {
    switch (overallLevel(log)) {
      case WaterAlertLevel.danger:
        return 'Danger';
      case WaterAlertLevel.warning:
        return 'Attention';
      case WaterAlertLevel.unknown:
        return 'No data';
      case WaterAlertLevel.normal:
        return 'Good';
    }
  }

  static String qualityNote(ParameterLog? log) {
    switch (overallLevel(log)) {
      case WaterAlertLevel.danger:
        return 'Dangerous pH, ammonia, or temperature detected. Take action right away.';
      case WaterAlertLevel.warning:
        return 'One or more readings are outside the safe range. Check the alerts below.';
      case WaterAlertLevel.unknown:
        return 'Log your first water reading to see aquarium health insights.';
      case WaterAlertLevel.normal:
        return 'Latest pH, ammonia, and temperature are within a healthy range.';
    }
  }
}
