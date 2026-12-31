import 'package:material_ui/material_ui.dart';

import '../widgets/common/theme_mode_button.dart';
import '../services/storage/reading_store.dart';
import 'parameters/add_water_reading_screen.dart';
import 'parameters/parameter_history_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onOpenTanks,
    required this.onOpenSchedule,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final VoidCallback onOpenTanks;
  final VoidCallback onOpenSchedule;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  String _fmtDateTime(BuildContext context, DateTime dt) {
    final date = '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    final time = TimeOfDay.fromDateTime(dt).format(context);
    return '$date, $time';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    const tankName = 'Living Room Reef';
    const tankCapacity = '120 L';

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        final medium = constraints.maxWidth >= 680;

        return AnimatedBuilder(
          animation: ReadingStore.instance,
          builder: (context, _) {
            final latest = ReadingStore.instance.latest;
            final readingsCount = ReadingStore.instance.readings.length;
            final waterQuality = _qualityLabel(latest);
            final waterQualityNote = _qualityNote(latest);
            final latestReadingTime = latest == null ? 'No readings yet' : _fmtDateTime(context, latest.loggedAt);
            final latestReadings = [
              _Reading(label: 'Temp', value: latest?.temperatureC == null ? '--' : '${latest!.temperatureC!.toStringAsFixed(1)} °C', ok: _tempOk(latest?.temperatureC)),
              _Reading(label: 'pH', value: latest?.ph == null ? '--' : latest!.ph!.toStringAsFixed(2), ok: _phOk(latest?.ph)),
              _Reading(label: 'Ammonia', value: latest?.ammoniaPpm == null ? '--' : '${latest!.ammoniaPpm!.toStringAsFixed(2)} ppm', ok: _ammoniaOk(latest?.ammoniaPpm)),
              _Reading(label: 'Status', value: waterQuality, ok: waterQuality == 'Good'),
            ];

            const alerts = [
              _AlertItem('Nitrate rising slowly', 'Do a 20% water change this week.', Icons.warning_amber_rounded, false),
              _AlertItem('Filter check due', 'Rinse filter media in tank water.', Icons.build_circle_outlined, false),
            ];
            const schedules = [
              _ScheduleItem('Water change', 'Tomorrow, 9:00 AM', Icons.water_drop_outlined),
              _ScheduleItem('Water test', 'Fri, 6:00 PM', Icons.science_outlined),
              _ScheduleItem('Feeding', 'Today, 8:00 PM', Icons.restaurant_outlined),
            ];

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(14)),
                      child: Icon(Icons.water, color: colors.onPrimaryContainer),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Aquapet', style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text('Your calm, healthy aquarium companion', style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    ThemeModeButton(themeMode: themeMode, onChanged: onThemeModeChanged),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.all(wide ? 24 : 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [colors.primary, const Color(0xFF00A6B5), colors.tertiary.withValues(alpha: 0.9)],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [BoxShadow(color: colors.primary.withValues(alpha: 0.22), blurRadius: 24, offset: const Offset(0, 10))],
                  ),
                  child: Wrap(
                    spacing: 24,
                    runSpacing: 18,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('FEATURED TANK', style: text.labelLarge?.copyWith(color: Colors.white70, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
                            const SizedBox(height: 10),
                            Text(tankName, style: text.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 8),
                            const Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                _Pill(icon: Icons.straighten, label: 'Capacity: $tankCapacity'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _Pill(icon: Icons.favorite, label: 'Health: $waterQuality'),
                            const SizedBox(height: 14),
                            Text(waterQualityNote, style: text.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.92))),
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                FilledButton.icon(
                                  onPressed: () async {
                                    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddWaterReadingScreen()));
                                  },
                                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: colors.primary),
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text('Log reading'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: onOpenSchedule,
                                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70)),
                                  icon: const Icon(Icons.event_available_outlined),
                                  label: const Text('View schedule'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 132,
                        height: 132,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), shape: BoxShape.circle),
                        child: const Icon(Icons.bubble_chart_rounded, color: Colors.white, size: 74),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _WaterQualityCard(waterQuality: waterQuality, note: waterQualityNote)),
                      const SizedBox(width: 16),
                      Expanded(child: _LatestReadingCard(time: latestReadingTime, readings: latestReadings, onViewHistory: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ParameterHistoryScreen()));
                      })),
                    ],
                  )
                else ...[
                  _WaterQualityCard(waterQuality: waterQuality, note: waterQualityNote),
                  const SizedBox(height: 14),
                  _LatestReadingCard(time: latestReadingTime, readings: latestReadings, onViewHistory: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ParameterHistoryScreen()));
                  }),
                ],
                const SizedBox(height: 20),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _AlertsCard(alerts: alerts)),
                      const SizedBox(width: 16),
                      Expanded(child: _SchedulesCard(schedules: schedules, onViewAll: onOpenSchedule)),
                    ],
                  )
                else ...[
                  _AlertsCard(alerts: alerts),
                  const SizedBox(height: 14),
                  _SchedulesCard(schedules: schedules, onViewAll: onOpenSchedule),
                ],
                const SizedBox(height: 18),
                GridView.count(
                  crossAxisCount: wide ? 4 : (medium ? 2 : 2),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: wide ? 1.5 : 1.35,
                  children: [
                    const _StatCard(icon: Icons.water_drop_outlined, label: 'Tank capacity', value: tankCapacity, color: Color(0xFFD7F0F5), onColor: Color(0xFF0A5D73)),
                    _StatCard(icon: Icons.science_outlined, label: 'Readings saved', value: '$readingsCount', color: colors.tertiaryContainer, onColor: colors.onTertiaryContainer),
                    _StatCard(icon: Icons.notifications_active_outlined, label: 'Active alerts', value: '${alerts.length}', color: colors.secondaryContainer, onColor: colors.onSecondaryContainer),
                    _StatCard(icon: Icons.event_note_outlined, label: 'Upcoming', value: '${schedules.length}', color: colors.surfaceContainerHighest, onColor: colors.onSurface),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  static bool _phOk(double? v) => v != null && v >= 6.5 && v <= 7.8;
  static bool _ammoniaOk(double? v) => v != null && v <= 0.02;
  static bool _tempOk(double? v) => v != null && v >= 22 && v <= 28;

  static String _qualityLabel(dynamic log) {
    if (log == null) return 'No data';
    final ok = _phOk(log.ph) && _ammoniaOk(log.ammoniaPpm) && _tempOk(log.temperatureC);
    return ok ? 'Good' : 'Attention';
  }

  static String _qualityNote(dynamic log) {
    if (log == null) return 'Log your first water reading to see aquarium health insights.';
    final ok = _phOk(log.ph) && _ammoniaOk(log.ammoniaPpm) && _tempOk(log.temperatureC);
    return ok
        ? 'Latest pH, ammonia, and temperature are within a healthy range.'
        : 'One or more readings need attention. Check pH, ammonia, or temperature.';
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _WaterQualityCard extends StatelessWidget {
  const _WaterQualityCard({required this.waterQuality, required this.note});
  final String waterQuality;
  final String note;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isGood = waterQuality.toLowerCase() == 'good';
    final isNoData = waterQuality.toLowerCase() == 'no data';
    final statusColor = isGood ? const Color(0xFF2E9B7A) : (isNoData ? colors.outline : const Color(0xFFF4B24C));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shield_outlined, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Water quality summary', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
                  child: Text(waterQuality, style: TextStyle(color: statusColor, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(note, style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant, height: 1.4)),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(value: isNoData ? 0.1 : (isGood ? 0.86 : 0.55), minHeight: 8, backgroundColor: colors.surfaceContainerHighest, color: statusColor),
            ),
            const SizedBox(height: 8),
            Text('Overall stability: ${isGood ? "Stable" : (isNoData ? "Waiting for data" : "Needs attention")}', style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _Reading {
  const _Reading({required this.label, required this.value, required this.ok});
  final String label;
  final String value;
  final bool ok;
}

class _LatestReadingCard extends StatelessWidget {
  const _LatestReadingCard({required this.time, required this.readings, required this.onViewHistory});
  final String time;
  final List<_Reading> readings;
  final VoidCallback onViewHistory;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.science_outlined, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Latest reading', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                TextButton(onPressed: onViewHistory, child: const Text('History')),
              ],
            ),
            Text(time, style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final r in readings)
                  Container(
                    width: 150,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.label, style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                        const SizedBox(height: 4),
                        Text(r.value, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(r.ok ? 'Normal' : 'Check', style: text.labelSmall?.copyWith(color: r.ok ? const Color(0xFF2E9B7A) : const Color(0xFFE06262), fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertItem {
  const _AlertItem(this.title, this.subtitle, this.icon, this.critical);
  final String title;
  final String subtitle;
  final IconData icon;
  final bool critical;
}

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({required this.alerts});
  final List<_AlertItem> alerts;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.notifications_active_outlined, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Active alerts', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                _CountBadge(count: alerts.length),
              ],
            ),
            const SizedBox(height: 8),
            for (final a in alerts) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: colors.surfaceContainerLow, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    Icon(a.icon, color: a.critical ? const Color(0xFFE06262) : const Color(0xFFF4B24C)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.title, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(a.subtitle, style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScheduleItem {
  const _ScheduleItem(this.title, this.when, this.icon);
  final String title;
  final String when;
  final IconData icon;
}

class _SchedulesCard extends StatelessWidget {
  const _SchedulesCard({required this.schedules, required this.onViewAll});
  final List<_ScheduleItem> schedules;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.event_note_outlined, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Upcoming schedules', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                TextButton(onPressed: onViewAll, child: const Text('View all')),
              ],
            ),
            for (final s in schedules) ...[
              const Divider(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(12)),
                  child: Icon(s.icon, color: colors.onPrimaryContainer),
                ),
                title: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(s.when),
                trailing: const Icon(Icons.chevron_right),
                onTap: onViewAll,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});
  final int count;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: colors.secondaryContainer, borderRadius: BorderRadius.circular(999)),
      child: Text('$count', style: TextStyle(color: colors.onSecondaryContainer, fontWeight: FontWeight.w700)),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.label, required this.value, required this.color, required this.onColor});
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: onColor),
          const SizedBox(height: 10),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: onColor)),
          Text(label, style: text.bodyMedium?.copyWith(color: onColor.withValues(alpha: 0.85))),
        ],
      ),
    );
  }
}
