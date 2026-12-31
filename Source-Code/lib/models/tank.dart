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
}
