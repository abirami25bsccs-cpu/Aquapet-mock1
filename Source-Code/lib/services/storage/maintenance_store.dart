import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../models/maintenance_log.dart';
import '../../models/maintenance_task.dart';
import 'preferences_service.dart';

class MaintenanceStore extends ChangeNotifier {
  MaintenanceStore._() {
    _seed();
  }

  static final MaintenanceStore instance = MaintenanceStore._();
  static const _tasksKey = 'aquapet.maintenanceTasks';
  static const _logsKey = 'aquapet.maintenanceLogs';

  final List<MaintenanceTask> _tasks = [];
  final List<MaintenanceLog> _logs = [];
  bool _loaded = false;

  void _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _tasks.addAll([
      MaintenanceTask(
        id: 'sample-water-change',
        title: 'Water change',
        taskType: 'water_change',
        dueAt: today.add(const Duration(days: 1, hours: 9)),
        frequencyDays: 7,
        reminderEnabled: true,
      ),
      MaintenanceTask(
        id: 'sample-water-test',
        title: 'Water test',
        taskType: 'test_water',
        dueAt: today.add(const Duration(days: 3, hours: 18)),
        frequencyDays: 3,
      ),
    ]);
  }

  /// All tasks sorted by due date.
  List<MaintenanceTask> get tasks =>
      List.unmodifiable([..._tasks]..sort((a, b) => a.dueAt.compareTo(b.dueAt)));

  List<MaintenanceTask> get activeTasks =>
      List.unmodifiable(tasks.where((t) => t.isActive).toList());

  /// Completed maintenance / feeding log entries, newest first.
  List<MaintenanceLog> get logs =>
      List.unmodifiable([..._logs]..sort((a, b) => b.completedAt.compareTo(a.completedAt)));

  /// Active tasks that are overdue at [now].
  List<MaintenanceTask> overdue([DateTime? now]) {
    final ref = now ?? DateTime.now();
    return activeTasks.where((t) => t.isOverdue(ref)).toList();
  }

  /// Active tasks that are due within the next 24 hours (not yet overdue).
  List<MaintenanceTask> dueSoon([DateTime? now]) {
    final ref = now ?? DateTime.now();
    return activeTasks.where((t) => t.isDueSoon(ref)).toList();
  }

  Future<void> load() async {
    if (_loaded) return;
    final rawTasks = await PreferencesService.instance.getString(_tasksKey);
    final rawLogs = await PreferencesService.instance.getString(_logsKey);
    if (rawTasks != null && rawTasks.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawTasks) as List<dynamic>;
        final loaded = decoded.map((e) => MaintenanceTask.fromJson(e as Map<String, dynamic>)).toList();
        if (loaded.isNotEmpty) {
          _tasks
            ..clear()
            ..addAll(loaded);
        }
      } catch (_) {
        // Keep seed.
      }
    }
    if (rawLogs != null && rawLogs.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawLogs) as List<dynamic>;
        _logs
          ..clear()
          ..addAll(decoded.map((e) => MaintenanceLog.fromJson(e as Map<String, dynamic>)));
      } catch (_) {
        // Ignore corrupt logs.
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await PreferencesService.instance.setString(
      _tasksKey,
      jsonEncode(_tasks.map((t) => t.toJson()).toList()),
    );
    await PreferencesService.instance.setString(
      _logsKey,
      jsonEncode(_logs.map((l) => l.toJson()).toList()),
    );
  }

  Future<void> addTask(MaintenanceTask task) async {
    _tasks.add(task);
    notifyListeners();
    await _persist();
  }

  Future<void> updateTask(MaintenanceTask task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    _tasks[index] = task;
    notifyListeners();
    await _persist();
  }

  Future<void> removeTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    await _persist();
  }

  /// Marks a task completed: writes a maintenance log and advances the due date
  /// when the task repeats, or deactivates it otherwise.
  Future<void> markCompleted(String taskId, {DateTime? completedAt}) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    final task = _tasks[index];
    final now = completedAt ?? DateTime.now();
    _logs.insert(
      0,
      MaintenanceLog(
        id: now.microsecondsSinceEpoch.toString(),
        tankId: task.tankId ?? 'demo-tank',
        taskId: task.id,
        actionType: task.taskType,
        completedAt: now,
      ),
    );
    if (task.frequencyDays != null && task.frequencyDays! > 0) {
      _tasks[index] = task.copyWith(dueAt: now.add(Duration(days: task.frequencyDays!)));
    } else {
      _tasks[index] = task.copyWith(isActive: false);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _tasks.clear();
    _logs.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> reset() async {
    _tasks.clear();
    _logs.clear();
    _seed();
    _loaded = true;
    notifyListeners();
    await _persist();
  }
}
