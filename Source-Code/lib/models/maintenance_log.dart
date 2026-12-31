class MaintenanceLog {
  const MaintenanceLog({
    required this.id,
    required this.tankId,
    required this.actionType,
    required this.completedAt,
    this.taskId,
    this.amount,
    this.notes,
  });

  final String id;
  final String tankId;
  final String? taskId;
  final String actionType;
  final DateTime completedAt;
  final String? amount;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'tankId': tankId,
        'taskId': taskId,
        'actionType': actionType,
        'completedAt': completedAt.toIso8601String(),
        'amount': amount,
        'notes': notes,
      };

  factory MaintenanceLog.fromJson(Map<String, dynamic> json) => MaintenanceLog(
        id: json['id'] as String,
        tankId: json['tankId'] as String? ?? '',
        taskId: json['taskId'] as String?,
        actionType: json['actionType'] as String? ?? 'other',
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ?? DateTime.now(),
        amount: json['amount'] as String?,
        notes: json['notes'] as String?,
      );
}
