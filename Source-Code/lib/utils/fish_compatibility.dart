import '../models/inhabitant.dart';
import '../models/tank.dart';

enum CompatibilityLevel { compatible, unknown, warning, conflict }

class CompatibilityIssue {
  const CompatibilityIssue({required this.level, required this.message});

  final CompatibilityLevel level;
  final String message;
}

class FishSpecies {
  const FishSpecies({
    required this.id,
    required this.name,
    required this.category,
    required this.water,
    required this.temperament,
    required this.minTankLiters,
    this.incompatibleIds = const [],
    this.aliases = const [],
  });

  final String id;
  final String name;

  /// fish, invertebrate
  final String category;

  /// freshwater, brackish, saltwater
  final String water;

  /// peaceful, semi-aggressive, aggressive
  final String temperament;
  final double minTankLiters;
  final List<String> incompatibleIds;
  final List<String> aliases;
}

class CompatibilityResult {
  const CompatibilityResult({
    required this.level,
    required this.issues,
    required this.unknownNames,
    required this.suggestions,
  });

  final CompatibilityLevel level;
  final List<CompatibilityIssue> issues;
  final List<String> unknownNames;
  final List<FishSpecies> suggestions;

  bool get isCompatible => level == CompatibilityLevel.compatible;
}

/// Checks if the inhabitants of a tank can live together.
/// The species list is local and works offline.
class FishCompatibilityService {
  const FishCompatibilityService._();

  static const _species = <FishSpecies>[
    FishSpecies(
      id: 'neon_tetra',
      name: 'Neon Tetra',
      category: 'fish',
      water: 'freshwater',
      temperament: 'peaceful',
      minTankLiters: 40,
      incompatibleIds: ['betta', 'angelfish', 'oscar'],
      aliases: ['neon tetras', 'neon', 'neon tetra fish'],
    ),
    FishSpecies(
      id: 'cardinal_tetra',
      name: 'Cardinal Tetra',
      category: 'fish',
      water: 'freshwater',
      temperament: 'peaceful',
      minTankLiters: 40,
      incompatibleIds: ['betta', 'angelfish', 'oscar'],
      aliases: ['cardinal tetras', 'cardinal'],
    ),
    FishSpecies(
      id: 'betta',
      name: 'Betta',
      category: 'fish',
      water: 'freshwater',
      temperament: 'semi-aggressive',
      minTankLiters: 20,
      incompatibleIds: [
        'neon_tetra',
        'cardinal_tetra',
        'guppy',
        'angelfish',
        'gourami',
        'goldfish',
        'cherry_shrimp',
        'barb',
      ],
      aliases: ['siamese fighting fish', 'fighting fish', 'betta fish', 'bettas'],
    ),
    FishSpecies(
      id: 'guppy',
      name: 'Guppy',
      category: 'fish',
      water: 'freshwater',
      temperament: 'peaceful',
      minTankLiters: 40,
      incompatibleIds: ['betta', 'angelfish', 'oscar'],
      aliases: ['guppies', 'guppy fish'],
    ),
    FishSpecies(
      id: 'goldfish',
      name: 'Goldfish',
      category: 'fish',
      water: 'freshwater',
      temperament: 'peaceful',
      minTankLiters: 80,
      incompatibleIds: ['neon_tetra', 'cardinal_tetra', 'betta', 'guppy', 'angelfish', 'cherry_shrimp'],
      aliases: ['fancy goldfish', 'gold fish', 'goldfishes'],
    ),
    FishSpecies(
      id: 'angelfish',
      name: 'Angelfish',
      category: 'fish',
      water: 'freshwater',
      temperament: 'semi-aggressive',
      minTankLiters: 100,
      incompatibleIds: ['neon_tetra', 'cardinal_tetra', 'guppy', 'betta', 'cherry_shrimp', 'barb'],
      aliases: ['angel fish', 'freshwater angelfish'],
    ),
    FishSpecies(
      id: 'oscar',
      name: 'Oscar',
      category: 'fish',
      water: 'freshwater',
      temperament: 'aggressive',
      minTankLiters: 200,
      incompatibleIds: [
        'neon_tetra',
        'cardinal_tetra',
        'guppy',
        'platy',
        'molly',
        'danio',
        'gourami',
        'barb',
        'cherry_shrimp',
        'snail',
        'corydoras',
      ],
      aliases: ['oscars', 'oscar fish', 'tiger oscar'],
    ),
    FishSpecies(
      id: 'clownfish',
      name: 'Clownfish',
      category: 'fish',
      water: 'saltwater',
      temperament: 'semi-aggressive',
      minTankLiters: 80,
      incompatibleIds: ['puffer'],
      aliases: ['clown fish', 'ocellaris clownfish', 'nemo'],
    ),
    FishSpecies(
      id: 'damselfish',
      name: 'Damselfish',
      category: 'fish',
      water: 'saltwater',
      temperament: 'aggressive',
      minTankLiters: 80,
      incompatibleIds: ['clownfish', 'snail'],
      aliases: ['damsel', 'blue damselfish', 'damsel fish'],
    ),
    FishSpecies(
      id: 'corydoras',
      name: 'Corydoras',
      category: 'fish',
      water: 'freshwater',
      temperament: 'peaceful',
      minTankLiters: 60,
      incompatibleIds: ['oscar'],
      aliases: ['cory', 'cories', 'cory catfish', 'cory cat'],
    ),
    FishSpecies(
      id: 'molly',
      name: 'Molly',
      category: 'fish',
      water: 'freshwater',
      temperament: 'peaceful',
      minTankLiters: 60,
      incompatibleIds: ['betta', 'oscar'],
      aliases: ['mollies', 'molly fish', 'sailfin molly'],
    ),
    FishSpecies(
      id: 'platy',
      name: 'Platy',
      category: 'fish',
      water: 'freshwater',
      temperament: 'peaceful',
      minTankLiters: 40,
      incompatibleIds: ['betta', 'oscar'],
      aliases: ['platies', 'platy fish'],
    ),
    FishSpecies(
      id: 'danio',
      name: 'Zebra Danio',
      category: 'fish',
      water: 'freshwater',
      temperament: 'peaceful',
      minTankLiters: 40,
      incompatibleIds: ['betta', 'angelfish', 'oscar'],
      aliases: ['zebrafish', 'zebra danios', 'danios', 'zebra fish'],
    ),
    FishSpecies(
      id: 'pleco',
      name: 'Pleco',
      category: 'fish',
      water: 'freshwater',
      temperament: 'peaceful',
      minTankLiters: 100,
      aliases: ['plecostomus', 'common pleco', 'bristlenose pleco', 'sucker fish'],
    ),
    FishSpecies(
      id: 'gourami',
      name: 'Gourami',
      category: 'fish',
      water: 'freshwater',
      temperament: 'semi-aggressive',
      minTankLiters: 60,
      incompatibleIds: ['betta', 'oscar', 'barb'],
      aliases: ['dwarf gourami', 'honey gourami', 'gouramis'],
    ),
    FishSpecies(
      id: 'barb',
      name: 'Tiger Barb',
      category: 'fish',
      water: 'freshwater',
      temperament: 'semi-aggressive',
      minTankLiters: 60,
      incompatibleIds: ['betta', 'angelfish', 'gourami', 'oscar'],
      aliases: ['tiger barbs', 'barbs', 'barb fish'],
    ),
    FishSpecies(
      id: 'cherry_shrimp',
      name: 'Cherry Shrimp',
      category: 'invertebrate',
      water: 'freshwater',
      temperament: 'peaceful',
      minTankLiters: 20,
      incompatibleIds: ['betta', 'goldfish', 'angelfish', 'oscar', 'puffer'],
      aliases: ['red cherry shrimp', 'shrimp', 'neocaridina', 'cherry shrimps'],
    ),
    FishSpecies(
      id: 'snail',
      name: 'Snail',
      category: 'invertebrate',
      water: 'freshwater',
      temperament: 'peaceful',
      minTankLiters: 20,
      incompatibleIds: ['puffer', 'oscar', 'damselfish'],
      aliases: ['nerite snail', 'mystery snail', 'nerite', 'mystery', 'apple snail'],
    ),
    FishSpecies(
      id: 'puffer',
      name: 'Puffer',
      category: 'fish',
      water: 'freshwater',
      temperament: 'aggressive',
      minTankLiters: 40,
      incompatibleIds: ['cherry_shrimp', 'snail', 'clownfish'],
      aliases: ['pufferfish', 'puffer fish', 'pea puffer', 'dwarf puffer'],
    ),
  ];

  static final Map<String, FishSpecies> _lookup = _buildLookup();

  static Map<String, FishSpecies> _buildLookup() {
    final map = <String, FishSpecies>{};
    for (final species in _species) {
      map[_normalize(species.name)] = species;
      map[_normalize(species.id)] = species;
      map[_normalize(species.id.replaceAll('_', ' '))] = species;
      for (final alias in species.aliases) {
        map[_normalize(alias)] = species;
      }
    }
    return map;
  }

  static String _normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

  static FishSpecies? speciesFor(String name) => _lookup[_normalize(name)];

  static List<FishSpecies> get allSpecies => List.unmodifiable(_species);

  static String _tankWater(String tankType) {
    switch (tankType) {
      case 'saltwater':
        return 'saltwater';
      case 'brackish':
        return 'brackish';
      default:
        return 'freshwater';
    }
  }

  static CompatibilityResult check({
    required Tank tank,
    required List<Inhabitant> inhabitants,
  }) {
    final conflicts = <CompatibilityIssue>[];
    final warnings = <CompatibilityIssue>[];
    final unknown = <String>[];
    final known = <({Inhabitant inhabitant, FishSpecies species})>[];
    final tankWater = _tankWater(tank.type);

    for (final inhabitant in inhabitants) {
      if (inhabitant.speciesType == 'plant') continue;
      final species = speciesFor(inhabitant.name);
      if (species == null) {
        if (!unknown.contains(inhabitant.name)) unknown.add(inhabitant.name);
        continue;
      }
      known.add((inhabitant: inhabitant, species: species));

      // Water type check.
      if (species.water != tankWater) {
        final message =
            '${inhabitant.name} needs ${species.water} water, but this tank is ${tank.type}.';
        if (species.water == 'brackish' || tankWater == 'brackish') {
          warnings.add(CompatibilityIssue(level: CompatibilityLevel.warning, message: message));
        } else {
          conflicts.add(CompatibilityIssue(level: CompatibilityLevel.conflict, message: message));
        }
      }

      // Tank size check.
      if (tank.volumeLiters < species.minTankLiters) {
        warnings.add(
          CompatibilityIssue(
            level: CompatibilityLevel.warning,
            message:
                '${inhabitant.name} needs at least ${species.minTankLiters.toStringAsFixed(0)} L. This tank has ${tank.volumeLiters.toStringAsFixed(0)} L.',
          ),
        );
      }
    }

    // Pair checks.
    final reportedPairs = <String>{};
    for (var i = 0; i < known.length; i++) {
      for (var j = i + 1; j < known.length; j++) {
        final a = known[i];
        final b = known[j];
        final pairKey = '${a.species.id}|${b.species.id}';
        if (!reportedPairs.add(pairKey)) continue;

        final explicit = a.species.incompatibleIds.contains(b.species.id) ||
            b.species.incompatibleIds.contains(a.species.id);
        final hasAggressive =
            a.species.temperament == 'aggressive' || b.species.temperament == 'aggressive';

        if (explicit) {
          conflicts.add(
            CompatibilityIssue(
              level: CompatibilityLevel.conflict,
              message: '${a.inhabitant.name} and ${b.inhabitant.name} are not compatible tank mates.',
            ),
          );
        } else if (hasAggressive) {
          final aggressive = a.species.temperament == 'aggressive' ? a : b;
          final other = identical(aggressive, a) ? b : a;
          conflicts.add(
            CompatibilityIssue(
              level: CompatibilityLevel.conflict,
              message:
                  '${aggressive.inhabitant.name} is aggressive and may attack ${other.inhabitant.name}.',
            ),
          );
        }
      }
    }

    final issues = [...conflicts, ...warnings];
    final level = conflicts.isNotEmpty
        ? CompatibilityLevel.conflict
        : warnings.isNotEmpty
            ? CompatibilityLevel.warning
            : unknown.isNotEmpty
                ? CompatibilityLevel.unknown
                : CompatibilityLevel.compatible;

    return CompatibilityResult(
      level: level,
      issues: issues,
      unknownNames: unknown,
      suggestions: _suggestions(tank: tank, known: known),
    );
  }

  static List<FishSpecies> _suggestions({
    required Tank tank,
    required List<({Inhabitant inhabitant, FishSpecies species})> known,
  }) {
    final tankWater = _tankWater(tank.type);
    final presentIds = known.map((k) => k.species.id).toSet();
    final result = <FishSpecies>[];

    for (final species in _species) {
      if (presentIds.contains(species.id)) continue;
      if (species.water != tankWater) continue;
      if (species.minTankLiters > tank.volumeLiters) continue;

      final clashes = known.any((k) {
        if (k.species.incompatibleIds.contains(species.id) ||
            species.incompatibleIds.contains(k.species.id)) {
          return true;
        }
        return k.species.temperament == 'aggressive' || species.temperament == 'aggressive';
      });
      if (clashes) continue;
      result.add(species);
    }
    return List.unmodifiable(result);
  }
}
