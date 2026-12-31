import 'package:material_ui/material_ui.dart';

import '../../models/feeding_task.dart';

class FeedingStore extends ChangeNotifier {
  FeedingStore._() {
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

  static final FeedingStore instance = FeedingStore._();

  final List<FeedingTask> _tasks = [];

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

  void add(FeedingTask task) {
    _tasks.add(task);
    notifyListeners();
  }

  void markCompleted(String id, {DateTime? completedAt}) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1 || _tasks[index].isCompleted) return;
    _tasks[index] = _tasks[index].copyWith(completedAt: completedAt ?? DateTime.now());
    notifyListeners();
  }

  void clear() {
    _tasks.clear();
    notifyListeners();
  }
}
