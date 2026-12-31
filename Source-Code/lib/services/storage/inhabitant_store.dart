import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../models/inhabitant.dart';
import 'preferences_service.dart';

class InhabitantStore extends ChangeNotifier {
  InhabitantStore._();

  static final InhabitantStore instance = InhabitantStore._();
  static const _storageKey = 'aquapet.inhabitants';

  final List<Inhabitant> _inhabitants = [];
  bool _loaded = false;

  List<Inhabitant> forTank(String tankId) =>
      List.unmodifiable(_inhabitants.where((i) => i.tankId == tankId));

  Future<void> load() async {
    if (_loaded) return;
    final raw = await PreferencesService.instance.getString(_storageKey);
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _inhabitants
          ..clear()
          ..addAll(decoded.map((e) => Inhabitant.fromJson(e as Map<String, dynamic>)));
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
      jsonEncode(_inhabitants.map((i) => i.toJson()).toList()),
    );
  }

  Future<void> add(Inhabitant item) async {
    _inhabitants.add(item);
    notifyListeners();
    await _persist();
  }

  Future<void> update(Inhabitant item) async {
    final index = _inhabitants.indexWhere((i) => i.id == item.id);
    if (index == -1) return;
    _inhabitants[index] = item;
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String id) async {
    _inhabitants.removeWhere((i) => i.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> removeForTank(String tankId) async {
    _inhabitants.removeWhere((i) => i.tankId == tankId);
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _inhabitants.clear();
    notifyListeners();
    await _persist();
  }
}
