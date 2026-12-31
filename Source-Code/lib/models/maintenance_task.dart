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

  bool isOverdue(DateTime now) => isActive && dueAt.isBefore(now);

  bool isDueSoon(DateTime now) => isActive && !dueAt.isBefore(now) && dueAt.isBefore(now.add(const Duration(days: 1)));

  MaintenanceTask copyWith({
    String? title,
    String? taskType,
    DateTime? dueAt,
    int? frequencyDays,
    bool? reminderEnabled,
    bool? isActive,
  }) {
    return MaintenanceTask(
      id: id,
      tankId: tankId,
      title: title ?? this.title,
      taskType: taskType ?? this.taskType,
      frequencyDays: frequencyDays ?? this.frequencyDays,
      dueAt: dueAt ?? this.dueAt,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tankId': tankId,
        'title': title,
        'taskType': taskType,
        'frequencyDays': frequencyDays,
        'dueAt': dueAt.toIso8601String(),
        'reminderEnabled': reminderEnabled,
        'isActive': isActive,
      };

  factory MaintenanceTask.fromJson(Map<String, dynamic> json) => MaintenanceTask(
        id: json['id'] as String,
        tankId: json['tankId'] as String?,
        title: json['title'] as String? ?? 'Task',
        taskType: json['taskType'] as String? ?? 'other',
        frequencyDays: (json['frequencyDays'] as num?)?.toInt(),
        dueAt: DateTime.tryParse(json['dueAt'] as String? ?? '') ?? DateTime.now(),
        reminderEnabled: json['reminderEnabled'] as bool? ?? false,
        isActive: json['isActive'] as bool? ?? true,
      );
}
