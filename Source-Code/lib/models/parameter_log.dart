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
}
