import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';

import 'package:aquapet/models/inhabitant.dart';
import 'package:aquapet/models/tank.dart';
import 'package:aquapet/screens/tanks/tank_detail_screen.dart';
import 'package:aquapet/services/storage/inhabitant_store.dart';
import 'package:aquapet/services/storage/tank_store.dart';
import 'package:aquapet/utils/fish_compatibility.dart';

void main() {
  const freshwaterTank = Tank(id: 't1', name: 'Community Tank', type: 'freshwater', volumeLiters: 120);

  Inhabitant fish(String name, {String id = 'i1', String type = 'fish'}) =>
      Inhabitant(id: id, tankId: 't1', name: name, speciesType: type, quantity: 1);

  setUp(() async {
    await TankStore.instance.reset();
    await InhabitantStore.instance.clear();
  });

  test('Peaceful community fish in a large freshwater tank are compatible', () {
    final result = FishCompatibilityService.check(
      tank: freshwaterTank,
      inhabitants: [
        fish('Neon Tetra', id: 'a'),
        fish('Corydoras', id: 'b'),
        fish('Cherry Shrimp', id: 'c', type: 'invertebrate'),
      ],
    );
    expect(result.level, CompatibilityLevel.compatible);
    expect(result.issues, isEmpty);
  });

  test('Known incompatible pair reports a conflict', () {
    final result = FishCompatibilityService.check(
      tank: freshwaterTank,
      inhabitants: [fish('Betta', id: 'a'), fish('Guppy', id: 'b')],
    );
    expect(result.level, CompatibilityLevel.conflict);
    expect(result.issues.any((i) => i.message.contains('not compatible')), isTrue);
  });

  test('Saltwater fish in a freshwater tank reports a conflict', () {
    final result = FishCompatibilityService.check(
      tank: freshwaterTank,
      inhabitants: [fish('Clownfish')],
    );
    expect(result.level, CompatibilityLevel.conflict);
    expect(result.issues.any((i) => i.message.contains('saltwater')), isTrue);
  });

  test('Tank that is too small reports a warning', () {
    final result = FishCompatibilityService.check(
      tank: const Tank(id: 't2', name: 'Small Tank', type: 'freshwater', volumeLiters: 30),
      inhabitants: [fish('Oscar')],
    );
    expect(result.level, CompatibilityLevel.warning);
    expect(result.issues.any((i) => i.message.contains('200 L')), isTrue);
  });

  test('Suggestions contain compatible species that fit the tank', () {
    final result = FishCompatibilityService.check(
      tank: freshwaterTank,
      inhabitants: [fish('Betta')],
    );
    final names = result.suggestions.map((s) => s.name).toList();
    expect(names, isNot(contains('Betta')));
    expect(names, isNot(contains('Guppy')));
    expect(names, isNot(contains('Clownfish')));
    expect(names, contains('Corydoras'));
  });

  test('Unknown species are listed for manual checking', () {
    final result = FishCompatibilityService.check(
      tank: freshwaterTank,
      inhabitants: [fish('Mystery Fish')],
    );
    expect(result.level, CompatibilityLevel.unknown);
    expect(result.unknownNames, ['Mystery Fish']);
  });

  testWidgets('Tank details show the fish compatibility card', (tester) async {
    await TankStore.instance.add(freshwaterTank);
    await InhabitantStore.instance.add(fish('Betta', id: 'a'));
    await InhabitantStore.instance.add(fish('Guppy', id: 'b'));

    await tester.pumpWidget(const MaterialApp(home: TankDetailScreen(tankId: 't1')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Fish compatibility'), 200);
    expect(find.text('Fish compatibility'), findsOneWidget);
    expect(find.text('Conflict'), findsOneWidget);
    expect(find.text('Tank mates to consider'), findsOneWidget);
  });
}
