enum TankType { freshwater, planted, saltwater, brackish }

extension TankTypeLabel on TankType {
  String get label {
    switch (this) {
      case TankType.freshwater:
        return 'Freshwater';
      case TankType.planted:
        return 'Planted';
      case TankType.saltwater:
        return 'Saltwater';
      case TankType.brackish:
        return 'Brackish';
    }
  }
}

enum HealthStatus { good, attention, risk }
