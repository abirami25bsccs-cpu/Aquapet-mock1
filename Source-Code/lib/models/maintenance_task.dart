class MaintenanceTask {
  const MaintenanceTask({
    required this.id,
    required this.title,
    required this.taskType,
    required this.dueAt,
    this.tankId,
    this.frequencyDays,
    this.reminderEnabled = false,
    this.isActive = true,
  });

  final String id;
  final String? tankId;
  final String title;
  final String taskType;
  final int? frequencyDays;
  final DateTime dueAt;
  final bool reminderEnabled;
  final bool isActive;
}
