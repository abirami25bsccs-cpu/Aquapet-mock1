class Tank {
  const Tank({
    required this.id,
    required this.name,
    required this.type,
    required this.volumeLiters,
    this.startDate,
    this.imagePath,
    this.notes,
  });

  final String id;
  final String name;
  final String type;
  final double volumeLiters;
  final DateTime? startDate;
  final String? imagePath;
  final String? notes;

  Tank copyWith({
    String? name,
    String? type,
    double? volumeLiters,
    DateTime? startDate,
    String? imagePath,
    String? notes,
  }) {
    return Tank(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      volumeLiters: volumeLiters ?? this.volumeLiters,
      startDate: startDate ?? this.startDate,
      imagePath: imagePath ?? this.imagePath,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'volumeLiters': volumeLiters,
        'startDate': startDate?.toIso8601String(),
        'imagePath': imagePath,
        'notes': notes,
      };

  factory Tank.fromJson(Map<String, dynamic> json) => Tank(
        id: json['id'] as String,
        name: json['name'] as String? ?? 'Tank',
        type: json['type'] as String? ?? 'freshwater',
        volumeLiters: (json['volumeLiters'] as num?)?.toDouble() ?? 0,
        startDate: json['startDate'] == null ? null : DateTime.tryParse(json['startDate'] as String),
        imagePath: json['imagePath'] as String?,
        notes: json['notes'] as String?,
      );
}
