import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../models/tank.dart';
import 'preferences_service.dart';

class TankStore extends ChangeNotifier {
  TankStore._() {
    _seed();
  }

  static final TankStore instance = TankStore._();
  static const _storageKey = 'aquapet.tanks';

  final List<Tank> _tanks = [];
  bool _loaded = false;

  bool get loaded => _loaded;

  List<Tank> get tanks => List.unmodifiable(_tanks);

  Tank? byId(String id) {
    for (final tank in _tanks) {
      if (tank.id == id) return tank;
    }
    return null;
  }

  void _seed() {
    _tanks.add(
      const Tank(
        id: 'demo-tank',
        name: 'Living Room Reef',
        type: 'planted',
        volumeLiters: 120,
      ),
    );
  }

  Future<void> load() async {
    if (_loaded) return;
    final raw = await PreferencesService.instance.getString(_storageKey);
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        final loaded = decoded.map((e) => Tank.fromJson(e as Map<String, dynamic>)).toList();
        if (loaded.isNotEmpty) {
          _tanks
            ..clear()
            ..addAll(loaded);
        }
      } catch (_) {
        // Corrupt data: keep seed.
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await PreferencesService.instance.setString(
      _storageKey,
      jsonEncode(_tanks.map((t) => t.toJson()).toList()),
    );
  }

  Future<void> add(Tank tank) async {
    _tanks.add(tank);
    notifyListeners();
    await _persist();
  }

  Future<void> update(Tank tank) async {
    final index = _tanks.indexWhere((t) => t.id == tank.id);
    if (index == -1) return;
    _tanks[index] = tank;
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String id) async {
    _tanks.removeWhere((t) => t.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _tanks.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> reset() async {
    _tanks.clear();
    _seed();
    _loaded = true;
    notifyListeners();
    await _persist();
  }
}
