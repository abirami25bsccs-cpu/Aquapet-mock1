import '../storage/feeding_store.dart';
import '../storage/maintenance_store.dart';

/// In-app reminders for due care tasks and feedings.
/// Works fully offline without platform notification plugins.
class ReminderItem {
  const ReminderItem({required this.title, required this.detail, required this.overdue});
  final String title;
  final String detail;
  final bool overdue;
}

class NotificationService {
  const NotificationService._();

  /// Returns reminders for overdue or due-soon maintenance tasks and feedings.
  /// Only tasks with reminders enabled are included, plus any overdue task.
  static List<ReminderItem> dueReminders([DateTime? now]) {
    final ref = now ?? DateTime.now();
    final reminders = <ReminderItem>[];

    for (final task in MaintenanceStore.instance.activeTasks) {
      final overdue = task.isOverdue(ref);
      final soon = task.isDueSoon(ref);
      if (overdue || (task.reminderEnabled && soon)) {
        reminders.add(
          ReminderItem(
            title: task.title,
            detail: overdue ? 'Care task is overdue' : 'Care task is due within 24 hours',
            overdue: overdue,
          ),
        );
      }
    }

    for (final feeding in FeedingStore.instance.upcoming) {
      if (!feeding.scheduledAt.isAfter(ref)) {
        reminders.add(
          ReminderItem(
            title: feeding.title,
            detail: 'Feeding is due now',
            overdue: true,
          ),
        );
      }
    }

    reminders.sort((a, b) => (b.overdue ? 1 : 0) - (a.overdue ? 1 : 0));
    return reminders;
  }
}
