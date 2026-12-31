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

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'food': food,
        'scheduledAt': scheduledAt.toIso8601String(),
        'amount': amount,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory FeedingTask.fromJson(Map<String, dynamic> json) => FeedingTask(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'Feeding',
        food: json['food'] as String? ?? 'Flakes',
        scheduledAt: DateTime.tryParse(json['scheduledAt'] as String? ?? '') ?? DateTime.now(),
        amount: json['amount'] as String?,
        completedAt: json['completedAt'] == null ? null : DateTime.tryParse(json['completedAt'] as String),
      );
}
