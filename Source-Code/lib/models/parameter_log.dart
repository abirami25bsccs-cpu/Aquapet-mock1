class ParameterLog {
  const ParameterLog({
    required this.id,
    required this.tankId,
    required this.loggedAt,
    this.temperatureC,
    this.ph,
    this.ammoniaPpm,
    this.nitritePpm,
    this.nitratePpm,
    this.gh,
    this.kh,
    this.salinityPpt,
    this.notes,
  });

  final String id;
  final String tankId;
  final DateTime loggedAt;
  final double? temperatureC;
  final double? ph;
  final double? ammoniaPpm;
  final double? nitritePpm;
  final double? nitratePpm;
  final double? gh;
  final double? kh;
  final double? salinityPpt;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'tankId': tankId,
        'loggedAt': loggedAt.toIso8601String(),
        'temperatureC': temperatureC,
        'ph': ph,
        'ammoniaPpm': ammoniaPpm,
        'nitritePpm': nitritePpm,
        'nitratePpm': nitratePpm,
        'gh': gh,
        'kh': kh,
        'salinityPpt': salinityPpt,
        'notes': notes,
      };

  factory ParameterLog.fromJson(Map<String, dynamic> json) => ParameterLog(
        id: json['id'] as String,
        tankId: json['tankId'] as String? ?? 'demo-tank',
        loggedAt: DateTime.tryParse(json['loggedAt'] as String? ?? '') ?? DateTime.now(),
        temperatureC: (json['temperatureC'] as num?)?.toDouble(),
        ph: (json['ph'] as num?)?.toDouble(),
        ammoniaPpm: (json['ammoniaPpm'] as num?)?.toDouble(),
        nitritePpm: (json['nitritePpm'] as num?)?.toDouble(),
        nitratePpm: (json['nitratePpm'] as num?)?.toDouble(),
        gh: (json['gh'] as num?)?.toDouble(),
        kh: (json['kh'] as num?)?.toDouble(),
        salinityPpt: (json['salinityPpt'] as num?)?.toDouble(),
        notes: json['notes'] as String?,
      );
}
