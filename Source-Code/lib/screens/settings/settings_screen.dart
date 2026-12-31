import 'package:material_ui/material_ui.dart';

import '../../services/notifications/notification_service.dart';
import '../../services/storage/feeding_store.dart';
import '../../services/storage/inhabitant_store.dart';
import '../../services/storage/maintenance_store.dart';
import '../../services/storage/preferences_service.dart';
import '../../services/storage/reading_store.dart';
import '../../services/storage/tank_store.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.themeMode, required this.onThemeModeChanged});

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _imperial = false;
  bool _notifications = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = PreferencesService.instance;
    final imperial = await prefs.loadImperialUnits();
    final notifications = await prefs.loadNotificationsEnabled();
    if (!mounted) return;
    setState(() {
      _imperial = imperial;
      _notifications = notifications;
      _loading = false;
    });
  }

  Future<void> _setTheme(ThemeMode mode) async {
    widget.onThemeModeChanged(mode);
    await PreferencesService.instance.saveThemeMode(mode);
  }

  Future<void> _setImperial(bool value) async {
    setState(() => _imperial = value);
    await PreferencesService.instance.saveImperialUnits(value);
  }

  Future<void> _setNotifications(bool value) async {
    setState(() => _notifications = value);
    await PreferencesService.instance.saveNotificationsEnabled(value);
  }

  Future<void> _resetData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset all data?'),
        content: const Text('This clears tanks, readings, tasks, inhabitants, and settings on this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Reset')),
        ],
      ),
    );
    if (confirmed != true) return;
    await TankStore.instance.reset();
    await ReadingStore.instance.clear();
    await MaintenanceStore.instance.reset();
    await InhabitantStore.instance.clear();
    await FeedingStore.instance.reset();
    await PreferencesService.instance.clearAll();
    await PreferencesService.instance.saveThemeMode(ThemeMode.system);
    await PreferencesService.instance.saveNotificationsEnabled(true);
    if (!mounted) return;
    setState(() {
      _imperial = false;
      _notifications = true;
    });
    widget.onThemeModeChanged(ThemeMode.system);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All data reset')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final dueReminders = NotificationService.dueReminders().length;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: _loading
            ? const Center(child: Text('Loading settings...'))
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    children: [
                      Text('Appearance', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Theme', style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 10),
                              SegmentedButton<ThemeMode>(
                                segments: const [
                                  ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto)),
                                  ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
                                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
                                ],
                                selected: {widget.themeMode},
                                onSelectionChanged: (selection) => _setTheme(selection.first),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('Units & reminders', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Card(
                        child: Column(
                          children: [
                            SwitchListTile(
                              title: const Text('Use °F and gallons'),
                              subtitle: const Text('Show temperatures in Fahrenheit and volumes in gallons'),
                              value: _imperial,
                              onChanged: _setImperial,
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              title: const Text('Task reminders'),
                              subtitle: Text(
                                _notifications
                                    ? (dueReminders == 0 ? 'Reminders on · nothing due now' : 'Reminders on · $dueReminders item(s) due')
                                    : 'Reminders off',
                              ),
                              value: _notifications,
                              onChanged: _setNotifications,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('Data', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Everything is stored on this device and works offline.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _resetData,
                                style: OutlinedButton.styleFrom(foregroundColor: colors.error, side: BorderSide(color: colors.error.withValues(alpha: 0.5))),
                                icon: const Icon(Icons.restart_alt),
                                label: const Text('Reset all data'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: Text('Aquapet 1.0.0 · Offline aquarium manager', style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
