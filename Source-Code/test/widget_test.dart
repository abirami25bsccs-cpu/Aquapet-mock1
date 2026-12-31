import 'package:flutter_test/flutter_test.dart';

import 'package:aquapet/app.dart';

void main() {
  testWidgets('App shell renders Aquapet navigation', (tester) async {
    await tester.pumpWidget(const AquapetApp());
    await tester.pumpAndSettle();

    expect(find.text('Aquapet'), findsWidgets);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Tanks'), findsWidgets);
    expect(find.text('Schedule'), findsWidgets);
    expect(find.text('Guide'), findsWidgets);
  });

  testWidgets('Theme mode button toggles label/icon state', (tester) async {
    await tester.pumpWidget(const AquapetApp());
    await tester.pumpAndSettle();

    // Dashboard is visible by default; all screens are in IndexedStack so multiple buttons exist.
    expect(find.byTooltip('Theme: System'), findsWidgets);
    await tester.tap(find.byTooltip('Theme: System').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Theme: Light'), findsWidgets);
  });
}
