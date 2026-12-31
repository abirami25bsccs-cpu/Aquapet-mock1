class Inhabitant {
  const Inhabitant({
    required this.id,
    required this.tankId,
    required this.name,
    required this.speciesType,
    required this.quantity,
    this.addedDate,
    this.notes,
  });

  final String id;
  final String tankId;
  final String name;
  final String speciesType;
  final int quantity;
  final DateTime? addedDate;
  final String? notes;
}
