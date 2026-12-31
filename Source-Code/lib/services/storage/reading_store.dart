import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../models/parameter_log.dart';
import 'preferences_service.dart';

class ReadingStore extends ChangeNotifier {
  ReadingStore._();
  static final ReadingStore instance = ReadingStore._();
  static const _storageKey = 'aquapet.readings';

  final List<ParameterLog> _readings = [];
  bool _loaded = false;

  List<ParameterLog> get readings => List.unmodifiable(_readings);

  ParameterLog? get latest => _readings.isEmpty ? null : _readings.first;

  Future<void> load() async {
    if (_loaded) return;
    final raw = await PreferencesService.instance.getString(_storageKey);
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _readings
          ..clear()
          ..addAll(decoded.map((e) => ParameterLog.fromJson(e as Map<String, dynamic>)));
      } catch (_) {
        // Ignore corrupt data.
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await PreferencesService.instance.setString(
      _storageKey,
      jsonEncode(_readings.map((r) => r.toJson()).toList()),
    );
  }

  Future<void> add(ParameterLog log) async {
    _readings.insert(0, log);
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _readings.clear();
    notifyListeners();
    await _persist();
  }
}
