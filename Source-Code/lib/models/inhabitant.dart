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

  Inhabitant copyWith({String? name, String? speciesType, int? quantity, String? notes}) {
    return Inhabitant(
      id: id,
      tankId: tankId,
      name: name ?? this.name,
      speciesType: speciesType ?? this.speciesType,
      quantity: quantity ?? this.quantity,
      addedDate: addedDate,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tankId': tankId,
        'name': name,
        'speciesType': speciesType,
        'quantity': quantity,
        'addedDate': addedDate?.toIso8601String(),
        'notes': notes,
      };

  factory Inhabitant.fromJson(Map<String, dynamic> json) => Inhabitant(
        id: json['id'] as String,
        tankId: json['tankId'] as String,
        name: json['name'] as String? ?? 'Inhabitant',
        speciesType: json['speciesType'] as String? ?? 'fish',
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        addedDate: json['addedDate'] == null ? null : DateTime.tryParse(json['addedDate'] as String),
        notes: json['notes'] as String?,
      );
}
