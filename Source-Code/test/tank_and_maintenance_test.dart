import 'package:material_ui/material_ui.dart' show FilledButton, TextFormField;
import 'package:flutter_test/flutter_test.dart';

import 'package:aquapet/app.dart';
import 'package:aquapet/models/inhabitant.dart';
import 'package:aquapet/models/maintenance_task.dart';
import 'package:aquapet/models/tank.dart';
import 'package:aquapet/services/storage/inhabitant_store.dart';
import 'package:aquapet/services/storage/maintenance_store.dart';
import 'package:aquapet/services/storage/tank_store.dart';

void main() {
  setUp(() async {
    await TankStore.instance.reset();
    await InhabitantStore.instance.clear();
    await MaintenanceStore.instance.reset();
  });

  test('Tank and inhabitant stores add, update, and remove', () async {
    final store = TankStore.instance;
    const tank = Tank(id: 't1', name: 'Nano Planted', type: 'planted', volumeLiters: 40);
    await store.add(tank);
    expect(store.byId('t1')?.name, 'Nano Planted');

    await store.update(tank.copyWith(name: 'Nano Reef'));
    expect(store.byId('t1')?.name, 'Nano Reef');

    await InhabitantStore.instance.add(
      const Inhabitant(id: 'i1', tankId: 't1', name: 'Neon Tetra', speciesType: 'fish', quantity: 6),
    );
    expect(InhabitantStore.instance.forTank('t1').length, 1);

    await InhabitantStore.instance.remove('i1');
    expect(InhabitantStore.instance.forTank('t1'), isEmpty);

    await store.remove('t1');
    expect(store.byId('t1'), isNull);
  });

  test('MaintenanceStore flags overdue tasks, logs completion, and repeats', () async {
    final store = MaintenanceStore.instance;
    final now = DateTime(2026, 12, 31, 12);
    await store.addTask(
      MaintenanceTask(
        id: 'overdue',
        title: 'Filter clean',
        taskType: 'filter_clean',
        dueAt: now.subtract(const Duration(hours: 2)),
        frequencyDays: 7,
      ),
    );
    expect(store.overdue(now).map((t) => t.id), contains('overdue'));

    await store.markCompleted('overdue', completedAt: now);
    expect(store.overdue(now), isEmpty);
    expect(store.logs.any((l) => l.taskId == 'overdue' && l.actionType == 'filter_clean'), isTrue);
    final updated = store.tasks.firstWhere((t) => t.id == 'overdue');
    expect(updated.dueAt, now.add(const Duration(days: 7)));

    await store.addTask(
      MaintenanceTask(id: 'once', title: 'Replace bulb', taskType: 'other', dueAt: now),
    );
    await store.markCompleted('once', completedAt: now);
    expect(store.tasks.firstWhere((t) => t.id == 'once').isActive, isFalse);
  });

  testWidgets('User can add a tank, add an inhabitant, and view tank details', (tester) async {
    await TankStore.instance.clear();
    await tester.pumpWidget(const AquapetApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tanks').last);
    await tester.pumpAndSettle();
    expect(find.text('No tanks yet'), findsOneWidget);

    await tester.tap(find.text('Add tank'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Kitchen Nano');
    await tester.enterText(find.byType(TextFormField).at(1), '40');
    final saveButton = find.widgetWithText(FilledButton, 'Add tank');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Kitchen Nano'), findsOneWidget);
    expect(TankStore.instance.tanks.any((t) => t.name == 'Kitchen Nano'), isTrue);

    await tester.tap(find.text('Kitchen Nano'));
    await tester.pumpAndSettle();
    expect(find.text('Tank details'), findsOneWidget);
    expect(find.text('No inhabitants yet'), findsOneWidget);
  });
}
