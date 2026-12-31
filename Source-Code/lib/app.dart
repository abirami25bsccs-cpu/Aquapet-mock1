import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/tanks_screen.dart';
import 'services/storage/feeding_store.dart';
import 'services/storage/inhabitant_store.dart';
import 'services/storage/maintenance_store.dart';
import 'services/storage/preferences_service.dart';
import 'services/storage/reading_store.dart';
import 'services/storage/tank_store.dart';
import 'theme/app_theme.dart';

class AquapetApp extends StatefulWidget {
  const AquapetApp({super.key});

  @override
  State<AquapetApp> createState() => _AquapetAppState();
}

class _AquapetAppState extends State<AquapetApp> {
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _initStores();
  }

  Future<void> _initStores() async {
    await TankStore.instance.load();
    await ReadingStore.instance.load();
    await FeedingStore.instance.load();
    await MaintenanceStore.instance.load();
    await InhabitantStore.instance.load();
    final savedTheme = await PreferencesService.instance.loadThemeMode();
    if (!mounted) return;
    setState(() => _themeMode = savedTheme);
  }

  void _setThemeMode(ThemeMode mode) => setState(() => _themeMode = mode);

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      DashboardScreen(
        onOpenTanks: () => setState(() => _selectedIndex = 1),
        onOpenSchedule: () => setState(() => _selectedIndex = 2),
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
      ),
      TanksScreen(themeMode: _themeMode, onThemeModeChanged: _setThemeMode),
      ScheduleScreen(themeMode: _themeMode, onThemeModeChanged: _setThemeMode),
      GuideScreen(themeMode: _themeMode, onThemeModeChanged: _setThemeMode),
    ];

    const destinations = [
      NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard_rounded),
        label: 'Dashboard',
      ),
      NavigationDestination(
        icon: Icon(Icons.water_drop_outlined),
        selectedIcon: Icon(Icons.water_drop),
        label: 'Tanks',
      ),
      NavigationDestination(
        icon: Icon(Icons.event_note_outlined),
        selectedIcon: Icon(Icons.event_note),
        label: 'Schedule',
      ),
      NavigationDestination(
        icon: Icon(Icons.menu_book_outlined),
        selectedIcon: Icon(Icons.menu_book),
        label: 'Guide',
      ),
    ];

    return MaterialApp(
      title: 'Aquapet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: LayoutBuilder(
        builder: (context, constraints) {
          final useRail = constraints.maxWidth >= 900;
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  if (useRail)
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                      labelType: NavigationRailLabelType.all,
                      leading: const Padding(
                        padding: EdgeInsets.only(top: 8, bottom: 12),
                        child: CircleAvatar(radius: 22, child: Icon(Icons.water)),
                      ),
                      destinations: const [
                        NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: Text('Dashboard')),
                        NavigationRailDestination(icon: Icon(Icons.water_drop_outlined), selectedIcon: Icon(Icons.water_drop), label: Text('Tanks')),
                        NavigationRailDestination(icon: Icon(Icons.event_note_outlined), selectedIcon: Icon(Icons.event_note), label: Text('Schedule')),
                        NavigationRailDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: Text('Guide')),
                      ],
                    ),
                  if (useRail) const VerticalDivider(width: 1),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: IndexedStack(index: _selectedIndex, children: screens),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: useRail
                ? null
                : NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                    destinations: destinations,
                  ),
          );
        },
      ),
    );
  }
}
