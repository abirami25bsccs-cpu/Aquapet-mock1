import 'package:material_ui/material_ui.dart';

import '../../models/inhabitant.dart';
import '../../models/tank.dart';
import '../../services/alerts/water_quality_alert_service.dart';
import '../../services/storage/inhabitant_store.dart';
import '../../services/storage/reading_store.dart';
import '../../services/storage/tank_store.dart';
import '../../utils/fish_compatibility.dart';
import '../../widgets/common/empty_state_card.dart';
import 'inhabitant_form_screen.dart';
import 'tank_form_screen.dart';

class TankDetailScreen extends StatelessWidget {
  const TankDetailScreen({super.key, required this.tankId});

  final String tankId;

  Future<void> _confirmDelete(BuildContext context, Tank tank) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete tank?'),
        content: Text('This removes "${tank.name}" and its inhabitants from this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    await InhabitantStore.instance.removeForTank(tank.id);
    await TankStore.instance.remove(tank.id);
    if (context.mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Tank details')),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: Listenable.merge([TankStore.instance, InhabitantStore.instance, ReadingStore.instance]),
          builder: (context, _) {
            final tank = TankStore.instance.byId(tankId);
            if (tank == null) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: EmptyStateCard(
                    icon: Icons.water_drop_outlined,
                    title: 'Tank not found',
                    message: 'This tank may have been removed.',
                  ),
                ),
              );
            }
            final inhabitants = InhabitantStore.instance.forTank(tank.id);
            final latest = ReadingStore.instance.latest;
            final health = WaterQualityAlertService.qualityLabel(latest);
            final level = WaterQualityAlertService.overallLevel(latest);

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(14)),
                              child: Icon(Icons.water, color: colors.onPrimaryContainer),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tank.name, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                                  Text(
                                    '${tank.type[0].toUpperCase()}${tank.type.substring(1)} · ${tank.volumeLiters.toStringAsFixed(0)} L',
                                    style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Edit tank',
                              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TankFormScreen(tank: tank))),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete tank',
                              onPressed: () => _confirmDelete(context, tank),
                              icon: Icon(Icons.delete_outline, color: colors.error),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Chip(avatar: const Icon(Icons.favorite_outline, size: 18), label: Text('Health: $health')),
                            if (tank.startDate != null)
                              Chip(
                                avatar: const Icon(Icons.event_outlined, size: 18),
                                label: Text('Started ${tank.startDate!.year}-${tank.startDate!.month.toString().padLeft(2, '0')}-${tank.startDate!.day.toString().padLeft(2, '0')}'),
                              ),
                          ],
                        ),
                        if (tank.notes != null && tank.notes!.trim().isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(tank.notes!, style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                        ],
                        if (level == WaterAlertLevel.unknown) ...[
                          const SizedBox(height: 10),
                          Text('Log a water reading to see live tank health.', style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: Text('Inhabitants', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                    FilledButton.tonalIcon(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => InhabitantFormScreen(tankId: tank.id))),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (inhabitants.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.pets_outlined,
                    title: 'No inhabitants yet',
                    message: 'Add fish, invertebrates, or plants to track what lives in this tank.',
                  )
                else
                  for (final item in inhabitants) ...[
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colors.secondaryContainer,
                          foregroundColor: colors.onSecondaryContainer,
                          child: Icon(switch (item.speciesType) {
                            'plant' => Icons.grass_outlined,
                            'invertebrate' => Icons.bug_report_outlined,
                            _ => Icons.pets_outlined,
                          }),
                        ),
                        title: Text('${item.name} ×${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text([
                          '${item.speciesType[0].toUpperCase()}${item.speciesType.substring(1)}',
                          if (item.notes != null && item.notes!.trim().isNotEmpty) item.notes!,
                        ].join(' · ')),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit inhabitant',
                              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => InhabitantFormScreen(tankId: tank.id, inhabitant: item))),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Remove inhabitant',
                              onPressed: () => InhabitantStore.instance.remove(item.id),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                const SizedBox(height: 8),
                _CompatibilityCard(tank: tank, inhabitants: inhabitants),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CompatibilityCard extends StatelessWidget {
  const _CompatibilityCard({required this.tank, required this.inhabitants});

  final Tank tank;
  final List<Inhabitant> inhabitants;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final result = FishCompatibilityService.check(tank: tank, inhabitants: inhabitants);
    final (label, color, icon) = switch (result.level) {
      CompatibilityLevel.compatible => ('Compatible', colors.primary, Icons.check_circle_outline),
      CompatibilityLevel.warning => ('Warning', colors.tertiary, Icons.warning_amber_rounded),
      CompatibilityLevel.conflict => ('Conflict', colors.error, Icons.error_outline),
      CompatibilityLevel.unknown => ('Check manually', colors.outline, Icons.help_outline),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.balance_outlined, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Fish compatibility',
                    style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                Chip(
                  avatar: Icon(icon, size: 18, color: color),
                  label: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (result.issues.isEmpty && result.unknownNames.isEmpty)
              Text(
                inhabitants.isEmpty
                    ? 'Add fish to check if they can live together.'
                    : 'All tracked inhabitants look compatible in this tank.',
                style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              )
            else ...[
              for (final issue in result.issues)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        issue.level == CompatibilityLevel.conflict
                            ? Icons.error_outline
                            : Icons.warning_amber_rounded,
                        size: 18,
                        color: issue.level == CompatibilityLevel.conflict ? colors.error : colors.tertiary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(issue.message, style: text.bodyMedium)),
                    ],
                  ),
                ),
              if (result.unknownNames.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 18, color: colors.outline),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Not in the built-in list: ${result.unknownNames.join(', ')}. Check these before adding.',
                        style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
            ],
            if (result.suggestions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Tank mates to consider', style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final species in result.suggestions.take(6)) Chip(label: Text(species.name)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
