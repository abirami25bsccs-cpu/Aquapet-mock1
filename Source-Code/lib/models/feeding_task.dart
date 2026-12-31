class FeedingTask {
  const FeedingTask({
    required this.id,
    required this.title,
    required this.food,
    required this.scheduledAt,
    this.amount,
    this.completedAt,
  });

  final String id;
  final String title;
  final String food;
  final DateTime scheduledAt;
  final String? amount;
  final DateTime? completedAt;

  bool get isCompleted => completedAt != null;

  FeedingTask copyWith({DateTime? completedAt}) {
    return FeedingTask(
      id: id,
      title: title,
      food: food,
      scheduledAt: scheduledAt,
      amount: amount,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
