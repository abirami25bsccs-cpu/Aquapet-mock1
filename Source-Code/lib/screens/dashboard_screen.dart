import 'package:material_ui/material_ui.dart';

import '../widgets/common/theme_mode_button.dart';
import '../services/alerts/water_quality_alert_service.dart';
import '../services/notifications/notification_service.dart';
import '../services/storage/feeding_store.dart';
import '../services/storage/maintenance_store.dart';
import '../services/storage/reading_store.dart';
import '../services/storage/tank_store.dart';
import 'parameters/add_water_reading_screen.dart';
import 'parameters/parameter_history_screen.dart';
import 'settings/settings_screen.dart';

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

  void _markFeedingCompleted(BuildContext context, String id) async {
    await FeedingStore.instance.markCompleted(id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feeding marked as completed')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final featuredTank = TankStore.instance.tanks.isEmpty ? null : TankStore.instance.tanks.first;
    final tankName = featuredTank?.name ?? 'Living Room Reef';
    final tankCapacity = '${(featuredTank?.volumeLiters ?? 120).toStringAsFixed(0)} L';

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        final medium = constraints.maxWidth >= 680;

        return AnimatedBuilder(
          animation: Listenable.merge([
            ReadingStore.instance,
            FeedingStore.instance,
            MaintenanceStore.instance,
            TankStore.instance,
          ]),
          builder: (context, _) {
            final latest = ReadingStore.instance.latest;
            final readingsCount = ReadingStore.instance.readings.length;
            final overallLevel = WaterQualityAlertService.overallLevel(latest);
            final waterQuality = WaterQualityAlertService.qualityLabel(latest);
            final waterQualityNote = WaterQualityAlertService.qualityNote(latest);
            final latestReadingTime = latest == null ? 'No readings yet' : _fmtDateTime(context, latest.loggedAt);
            final parameterStatuses = WaterQualityAlertService.statuses(latest);
            final latestReadings = [
              ...parameterStatuses.map(
                (s) => _Reading(label: s.label, value: s.value, level: s.level, safeRange: s.safeRange),
              ),
              _Reading(label: 'Status', value: waterQuality, level: overallLevel, safeRange: 'Overall water quality'),
            ];

            final alerts = WaterQualityAlertService.evaluate(latest)
                .map(
                  (a) => _AlertItem(
                    a.title,
                    a.detail,
                    a.level == WaterAlertLevel.danger ? Icons.error_outline_rounded : Icons.warning_amber_rounded,
                    a.level,
                  ),
                )
                .toList();
            final schedules = [
              ...MaintenanceStore.instance.activeTasks.map(
                (t) => _ScheduleItem(t.title, _fmtDateTime(context, t.dueAt), Icons.task_alt_outlined),
              ),
              ...FeedingStore.instance.upcoming.map(
                (f) => _ScheduleItem(f.title, _fmtDateTime(context, f.scheduledAt), Icons.restaurant_outlined, feedingId: f.id),
              ),
            ];
            final reminders = NotificationService.dueReminders();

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
                    const SizedBox(width: 4),
                    IconButton.filledTonal(
                      tooltip: 'Settings',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SettingsScreen(themeMode: themeMode, onThemeModeChanged: onThemeModeChanged),
                        ),
                      ),
                      icon: const Icon(Icons.settings_outlined),
                    ),
                    const SizedBox(width: 8),
                    ThemeModeButton(themeMode: themeMode, onChanged: onThemeModeChanged),
                  ],
                ),
                if (reminders.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _RemindersBanner(reminders: reminders),
                ],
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
                            Wrap(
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
                      Expanded(child: _WaterQualityCard(level: overallLevel, waterQuality: waterQuality, note: waterQualityNote)),
                      const SizedBox(width: 16),
                      Expanded(child: _LatestReadingCard(time: latestReadingTime, readings: latestReadings, onViewHistory: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ParameterHistoryScreen()));
                      })),
                    ],
                  )
                else ...[
                  _WaterQualityCard(level: overallLevel, waterQuality: waterQuality, note: waterQualityNote),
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
                      Expanded(child: _SchedulesCard(schedules: schedules, onViewAll: onOpenSchedule, onMarkFed: (id) => _markFeedingCompleted(context, id))),
                    ],
                  )
                else ...[
                  _AlertsCard(alerts: alerts),
                  const SizedBox(height: 14),
                  _SchedulesCard(schedules: schedules, onViewAll: onOpenSchedule, onMarkFed: (id) => _markFeedingCompleted(context, id)),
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
                    _StatCard(icon: Icons.water_drop_outlined, label: 'Tank capacity', value: tankCapacity, color: const Color(0xFFD7F0F5), onColor: const Color(0xFF0A5D73)),
                    _StatCard(icon: Icons.science_outlined, label: 'Readings saved', value: '$readingsCount', color: colors.tertiaryContainer, onColor: colors.onTertiaryContainer),
                    _StatCard(
                      icon: Icons.notifications_active_outlined,
                      label: 'Active alerts',
                      value: '${alerts.length}',
                      color: overallLevel == WaterAlertLevel.danger ? const Color(0xFFFADBD8) : colors.secondaryContainer,
                      onColor: overallLevel == WaterAlertLevel.danger ? const Color(0xFFB3261E) : colors.onSecondaryContainer,
                    ),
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
  const _WaterQualityCard({required this.level, required this.waterQuality, required this.note});
  final WaterAlertLevel level;
  final String waterQuality;
  final String note;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final statusColor = switch (level) {
      WaterAlertLevel.normal => const Color(0xFF2E9B7A),
      WaterAlertLevel.warning => const Color(0xFFF4B24C),
      WaterAlertLevel.danger => const Color(0xFFE06262),
      WaterAlertLevel.unknown => colors.outline,
    };
    final progress = switch (level) {
      WaterAlertLevel.normal => 0.86,
      WaterAlertLevel.warning => 0.55,
      WaterAlertLevel.danger => 0.25,
      WaterAlertLevel.unknown => 0.1,
    };
    final stability = switch (level) {
      WaterAlertLevel.normal => 'Stable',
      WaterAlertLevel.warning => 'Needs attention',
      WaterAlertLevel.danger => 'At risk',
      WaterAlertLevel.unknown => 'Waiting for data',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(level == WaterAlertLevel.danger ? Icons.gpp_bad_outlined : Icons.shield_outlined, color: statusColor),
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
              child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: colors.surfaceContainerHighest, color: statusColor),
            ),
            const SizedBox(height: 8),
            Text('Overall stability: $stability', style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _Reading {
  const _Reading({required this.label, required this.value, required this.level, required this.safeRange});
  final String label;
  final String value;
  final WaterAlertLevel level;
  final String safeRange;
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
    final hasDanger = readings.any((r) => r.level == WaterAlertLevel.danger);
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
            if (hasDanger) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFFE06262).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE06262).withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 18, color: Color(0xFFE06262)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Dangerous reading detected — check alerts below.',
                        style: text.bodySmall?.copyWith(color: const Color(0xFFB3261E), fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final r in readings)
                  _ReadingTile(reading: r),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadingTile extends StatelessWidget {
  const _ReadingTile({required this.reading});
  final _Reading reading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isDanger = reading.level == WaterAlertLevel.danger;
    final isWarning = reading.level == WaterAlertLevel.warning;
    final accentColor = switch (reading.level) {
      WaterAlertLevel.danger => const Color(0xFFE06262),
      WaterAlertLevel.warning => const Color(0xFFF4B24C),
      WaterAlertLevel.normal => const Color(0xFF2E9B7A),
      WaterAlertLevel.unknown => colors.outline,
    };
    final background = isDanger
        ? const Color(0xFFE06262).withValues(alpha: 0.12)
        : isWarning
            ? const Color(0xFFF4B24C).withValues(alpha: 0.10)
            : colors.surfaceContainerLow;
    final borderColor = isDanger || isWarning ? accentColor.withValues(alpha: 0.45) : colors.outlineVariant.withValues(alpha: 0.5);
    final icon = switch (reading.level) {
      WaterAlertLevel.danger => Icons.error_rounded,
      WaterAlertLevel.warning => Icons.warning_amber_rounded,
      WaterAlertLevel.normal => Icons.check_circle_outline_rounded,
      WaterAlertLevel.unknown => Icons.help_outline_rounded,
    };

    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: isDanger ? 1.6 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(reading.label, style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant))),
              if (isDanger || isWarning) Icon(icon, size: 16, color: accentColor),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            reading.value,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: isDanger ? const Color(0xFFB3261E) : null),
          ),
          const SizedBox(height: 4),
          Text(
            reading.level.label,
            style: text.labelSmall?.copyWith(color: accentColor, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text('Safe: ${reading.safeRange}', style: text.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _AlertItem {
  const _AlertItem(this.title, this.subtitle, this.icon, this.level);
  final String title;
  final String subtitle;
  final IconData icon;
  final WaterAlertLevel level;
}

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({required this.alerts});
  final List<_AlertItem> alerts;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final dangerCount = alerts.where((a) => a.level == WaterAlertLevel.danger).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(dangerCount > 0 ? Icons.error_outline_rounded : Icons.notifications_active_outlined,
                    color: dangerCount > 0 ? const Color(0xFFE06262) : colors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Active alerts', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                _CountBadge(count: alerts.length, danger: dangerCount > 0),
              ],
            ),
            const SizedBox(height: 8),
            if (alerts.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No water quality alerts. All logged parameters are within safe ranges.',
                  style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
            for (final a in alerts) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: a.level == WaterAlertLevel.danger
                      ? const Color(0xFFE06262).withValues(alpha: 0.10)
                      : const Color(0xFFF4B24C).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: a.level == WaterAlertLevel.danger
                        ? const Color(0xFFE06262).withValues(alpha: 0.40)
                        : const Color(0xFFF4B24C).withValues(alpha: 0.30),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(a.icon, color: a.level == WaterAlertLevel.danger ? const Color(0xFFE06262) : const Color(0xFFF4B24C)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.title, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700, color: a.level == WaterAlertLevel.danger ? const Color(0xFFB3261E) : null)),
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
  const _ScheduleItem(this.title, this.when, this.icon, {this.feedingId});
  final String title;
  final String when;
  final IconData icon;
  final String? feedingId;
}

class _SchedulesCard extends StatelessWidget {
  const _SchedulesCard({required this.schedules, required this.onViewAll, required this.onMarkFed});
  final List<_ScheduleItem> schedules;
  final VoidCallback onViewAll;
  final ValueChanged<String> onMarkFed;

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
                trailing: s.feedingId == null
                    ? const Icon(Icons.chevron_right)
                    : IconButton(
                        tooltip: 'Mark feeding as completed',
                        icon: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF2E9B7A)),
                        onPressed: () => onMarkFed(s.feedingId!),
                      ),
                onTap: s.feedingId == null ? onViewAll : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.danger});
  final int count;
  final bool danger;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: danger ? const Color(0xFFE06262).withValues(alpha: 0.16) : colors.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: TextStyle(color: danger ? const Color(0xFFB3261E) : colors.onSecondaryContainer, fontWeight: FontWeight.w700),
      ),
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

class _RemindersBanner extends StatelessWidget {
  const _RemindersBanner({required this.reminders});
  final List<ReminderItem> reminders;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hasOverdue = reminders.any((r) => r.overdue);
    final color = hasOverdue ? const Color(0xFFE06262) : const Color(0xFFF4B24C);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(hasOverdue ? Icons.notifications_active_rounded : Icons.notifications_outlined, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                hasOverdue ? 'Reminders: action needed' : 'Reminders',
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: hasOverdue ? const Color(0xFFB3261E) : null),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final r in reminders.take(3))
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('${r.title} — ${r.detail}', style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ),
        ],
      ),
    );
  }
}
