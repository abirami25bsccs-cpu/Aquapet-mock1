import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../models/feeding_task.dart';
import 'preferences_service.dart';

class FeedingStore extends ChangeNotifier {
  FeedingStore._() {
    _seed();
  }

  static final FeedingStore instance = FeedingStore._();
  static const _storageKey = 'aquapet.feedingTasks';

  final List<FeedingTask> _tasks = [];
  bool _loaded = false;

  void _seed() {
    final base = DateTime.now();
    final rounded = DateTime(base.year, base.month, base.day, base.hour, base.minute);
    _tasks.addAll([
      FeedingTask(
        id: 'sample-feeding-1',
        title: 'Next meal',
        food: 'Flakes',
        amount: '1 pinch',
        scheduledAt: rounded.add(const Duration(hours: 3)),
      ),
      FeedingTask(
        id: 'sample-feeding-2',
        title: 'Evening feeding',
        food: 'Pellets',
        amount: '1 pinch',
        scheduledAt: rounded.add(const Duration(hours: 16)),
      ),
    ]);
  }

  List<FeedingTask> get tasks => List.unmodifiable(_tasks);

  /// Pending feedings, soonest first.
  List<FeedingTask> get upcoming {
    final pending = _tasks.where((t) => !t.isCompleted).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return List.unmodifiable(pending);
  }

  /// Completed feedings, most recent first.
  List<FeedingTask> get completed {
    final done = _tasks.where((t) => t.isCompleted).toList()
      ..sort((a, b) => (b.completedAt ?? b.scheduledAt).compareTo(a.completedAt ?? a.scheduledAt));
    return List.unmodifiable(done);
  }

  FeedingTask? get next => upcoming.isEmpty ? null : upcoming.first;

  Future<void> load() async {
    if (_loaded) return;
    final raw = await PreferencesService.instance.getString(_storageKey);
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        final loaded = decoded.map((e) => FeedingTask.fromJson(e as Map<String, dynamic>)).toList();
        if (loaded.isNotEmpty) {
          _tasks
            ..clear()
            ..addAll(loaded);
        }
      } catch (_) {
        // Keep seed data.
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await PreferencesService.instance.setString(
      _storageKey,
      jsonEncode(_tasks.map((t) => t.toJson()).toList()),
    );
  }

  Future<void> add(FeedingTask task) async {
    _tasks.add(task);
    notifyListeners();
    await _persist();
  }

  Future<void> markCompleted(String id, {DateTime? completedAt}) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1 || _tasks[index].isCompleted) return;
    _tasks[index] = _tasks[index].copyWith(completedAt: completedAt ?? DateTime.now());
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _tasks.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> reset() async {
    _tasks.clear();
    _seed();
    _loaded = true;
    notifyListeners();
    await _persist();
  }
}
