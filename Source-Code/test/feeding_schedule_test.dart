import 'package:material_ui/material_ui.dart' show TextFormField;
import 'package:flutter_test/flutter_test.dart';

import 'package:aquapet/app.dart';
import 'package:aquapet/models/feeding_task.dart';
import 'package:aquapet/services/storage/feeding_store.dart';

void main() {
  setUp(() => FeedingStore.instance.clear());

  test('FeedingStore adds sorted upcoming feedings and marks them completed', () {
    final now = DateTime.now();
    final later = FeedingTask(id: 'later', title: 'Evening', food: 'Pellets', scheduledAt: now.add(const Duration(hours: 8)));
    final sooner = FeedingTask(id: 'sooner', title: 'Morning', food: 'Flakes', scheduledAt: now.add(const Duration(hours: 2)));
    final store = FeedingStore.instance;

    store.add(later);
    store.add(sooner);
    expect(store.upcoming.map((t) => t.id), ['sooner', 'later']);

    store.markCompleted('sooner');
    expect(store.upcoming.map((t) => t.id), ['later']);
    expect(store.completed.map((t) => t.id), ['sooner']);
    expect(store.completed.first.completedAt, isNotNull);
    expect(store.next?.id, 'later');
  });

  testWidgets('User can add a feeding time, view upcoming, and mark it completed', (tester) async {
    await tester.pumpWidget(const AquapetApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Schedule').last);
    await tester.pumpAndSettle();
    expect(find.text('Upcoming feedings'), findsOneWidget);

    await tester.tap(find.text('Add feeding time'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(3));
    await tester.enterText(fields.at(0), 'Morning meal');
    await tester.enterText(fields.at(1), 'Flakes');
    await tester.enterText(fields.at(2), '1 pinch');
    await tester.tap(find.text('Save feeding time'));
    await tester.pumpAndSettle();

    expect(find.text('Morning meal'), findsOneWidget);
    expect(FeedingStore.instance.upcoming.any((t) => t.title == 'Morning meal'), isTrue);

    await tester.tap(find.text('Mark completed').first);
    await tester.pumpAndSettle();

    expect(find.text('Completed feedings'), findsOneWidget);
    expect(FeedingStore.instance.completed.any((t) => t.title == 'Morning meal'), isTrue);
    expect(FeedingStore.instance.upcoming.any((t) => t.title == 'Morning meal'), isFalse);
  });
}
