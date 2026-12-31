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
}
