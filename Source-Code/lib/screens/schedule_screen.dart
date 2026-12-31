import 'package:material_ui/material_ui.dart';

import '../models/feeding_task.dart';
import '../models/maintenance_task.dart';
import '../services/storage/feeding_store.dart';
import '../services/storage/maintenance_store.dart';
import '../services/storage/tank_store.dart';
import '../widgets/common/theme_mode_button.dart';
import 'schedule/add_feeding_screen.dart';
import 'schedule/add_task_screen.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key, required this.themeMode, required this.onThemeModeChanged});

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  String _fmtDateTime(BuildContext context, DateTime dt) {
    final date = '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    final time = TimeOfDay.fromDateTime(dt).format(context);
    return '$date, $time';
  }

  Future<void> _openAddFeeding(BuildContext context) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddFeedingScreen()));
  }

  Future<void> _openAddTask(BuildContext context, {MaintenanceTask? task}) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddTaskScreen(task: task)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return AnimatedBuilder(
      animation: Listenable.merge([FeedingStore.instance, MaintenanceStore.instance, TankStore.instance]),
      builder: (context, _) {
        final upcoming = FeedingStore.instance.upcoming;
        final completed = FeedingStore.instance.completed;
        final now = DateTime.now();
        final activeTasks = MaintenanceStore.instance.activeTasks;
        final overdueCount = MaintenanceStore.instance.overdue(now).length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Row(
              children: [
                Expanded(child: Text('Care schedule', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
                ThemeModeButton(themeMode: themeMode, onChanged: onThemeModeChanged),
              ],
            ),
            const SizedBox(height: 6),
            Text('Stay on top of feeding times, water changes, and tests.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => _openAddFeeding(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add feeding time'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _openAddTask(context),
                  icon: const Icon(Icons.add_task_outlined),
                  label: const Text('Add care task'),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Icon(Icons.restaurant_outlined, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Upcoming feedings', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                _Badge(count: upcoming.length),
              ],
            ),
            const SizedBox(height: 10),
            if (upcoming.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('No feedings scheduled yet. Add a feeding time above to get started.',
                      style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                ),
              )
            else
              for (final task in upcoming) ...[
                _FeedingCard(
                  task: task,
                  timeText: _fmtDateTime(context, task.scheduledAt),
                  overdue: !task.scheduledAt.isAfter(now),
                  onCompleted: () async {
                    await FeedingStore.instance.markCompleted(task.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${task.title} marked as completed')));
                  },
                ),
                const SizedBox(height: 10),
              ],
            if (completed.isNotEmpty) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF2E9B7A)),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Completed feedings', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                  _Badge(count: completed.length),
                ],
              ),
              const SizedBox(height: 10),
              for (final task in completed.take(5)) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_rounded, color: Color(0xFF2E9B7A)),
                    title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${task.food}${task.amount == null ? '' : ' · ${task.amount}'} · Fed ${_fmtDateTime(context, task.completedAt!)}'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
            const SizedBox(height: 22),
            Row(
              children: [
                Icon(Icons.build_circle_outlined, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Care tasks', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                if (overdueCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFE06262).withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)),
                    child: Text('$overdueCount overdue', style: const TextStyle(color: Color(0xFFB3261E), fontWeight: FontWeight.w700, fontSize: 12)),
                  )
                else
                  _Badge(count: activeTasks.length),
              ],
            ),
            const SizedBox(height: 10),
            if (activeTasks.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('No care tasks yet. Add a water change, filter clean, or water test task.',
                      style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                ),
              )
            else
              for (final task in activeTasks) ...[
                _TaskCard(
                  task: task,
                  timeText: _fmtDateTime(context, task.dueAt),
                  overdue: task.isOverdue(now),
                  tankName: task.tankId == null ? null : TankStore.instance.byId(task.tankId!)?.name,
                  onCompleted: () async {
                    await MaintenanceStore.instance.markCompleted(task.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${task.title} marked done')));
                  },
                  onEdit: () => _openAddTask(context, task: task),
                  onDelete: () async {
                    await MaintenanceStore.instance.removeTask(task.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${task.title} removed')));
                  },
                ),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: colors.primary),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Completed tasks are saved to your history and repeat automatically when a frequency is set.', style: text.bodyMedium)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.count});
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

class _FeedingCard extends StatelessWidget {
  const _FeedingCard({required this.task, required this.timeText, required this.overdue, required this.onCompleted});
  final FeedingTask task;
  final String timeText;
  final bool overdue;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: colors.secondaryContainer, borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.restaurant_outlined, color: colors.onSecondaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(task.title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(timeText, style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                    ],
                  ),
                ),
                if (overdue)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFF4B24C).withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)),
                    child: const Text('Due', style: TextStyle(color: Color(0xFFB26A00), fontWeight: FontWeight.w700, fontSize: 11)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${task.food}${task.amount == null ? '' : ' · ${task.amount}'}',
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: onCompleted,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Mark completed'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.timeText,
    required this.overdue,
    required this.onCompleted,
    required this.onEdit,
    required this.onDelete,
    this.tankName,
  });

  final MaintenanceTask task;
  final String timeText;
  final bool overdue;
  final VoidCallback onCompleted;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String? tankName;

  IconData get _icon => switch (task.taskType) {
        'water_change' => Icons.water_drop_outlined,
        'filter_clean' => Icons.cleaning_services_outlined,
        'test_water' => Icons.science_outlined,
        _ => Icons.task_alt_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: colors.tertiaryContainer, borderRadius: BorderRadius.circular(12)),
                  child: Icon(_icon, color: colors.onTertiaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(task.title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                        [
                          timeText,
                          ?tankName,
                          if (task.frequencyDays != null) 'every ${task.frequencyDays} days',
                        ].join(' · '),
                        style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (overdue)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFE06262).withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)),
                    child: const Text('Overdue', style: TextStyle(color: Color(0xFFB3261E), fontWeight: FontWeight.w700, fontSize: 11)),
                  )
                else if (task.reminderEnabled)
                  Icon(Icons.notifications_active_outlined, size: 18, color: colors.primary),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(tooltip: 'Edit task', onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
                IconButton(tooltip: 'Delete task', onPressed: onDelete, icon: Icon(Icons.delete_outline, color: colors.error)),
                const SizedBox(width: 4),
                FilledButton.tonalIcon(
                  onPressed: onCompleted,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Mark done'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
