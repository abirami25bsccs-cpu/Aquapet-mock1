import 'package:material_ui/material_ui.dart';

import '../services/alerts/water_quality_alert_service.dart';
import '../services/storage/inhabitant_store.dart';
import '../services/storage/reading_store.dart';
import '../services/storage/tank_store.dart';
import '../widgets/common/empty_state_card.dart';
import '../widgets/common/theme_mode_button.dart';
import 'tanks/tank_detail_screen.dart';
import 'tanks/tank_form_screen.dart';

class TanksScreen extends StatelessWidget {
  const TanksScreen({super.key, required this.themeMode, required this.onThemeModeChanged});

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return AnimatedBuilder(
      animation: Listenable.merge([TankStore.instance, InhabitantStore.instance, ReadingStore.instance]),
      builder: (context, _) {
        final tanks = TankStore.instance.tanks;
        final latest = ReadingStore.instance.latest;
        final health = WaterQualityAlertService.qualityLabel(latest);
        final level = WaterQualityAlertService.overallLevel(latest);

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              children: [
                Expanded(child: Text('My tanks', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
                ThemeModeButton(themeMode: themeMode, onChanged: onThemeModeChanged),
              ],
            ),
            const SizedBox(height: 6),
            Text('Manage your aquariums and their inhabitants.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TankFormScreen())),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add tank'),
              ),
            ),
            const SizedBox(height: 18),
            if (tanks.isEmpty)
              const EmptyStateCard(
                icon: Icons.water_drop_outlined,
                title: 'No tanks yet',
                message: 'Add your first aquarium to track water parameters, maintenance, and livestock.',
              )
            else
              for (final tank in tanks) ...[
                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TankDetailScreen(tankId: tank.id))),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: level == WaterAlertLevel.danger
                                  ? const Color(0xFFE06262).withValues(alpha: 0.14)
                                  : colors.primaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(Icons.water, color: colors.onPrimaryContainer),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tank.name, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                                const SizedBox(height: 2),
                                Text(
                                  '${tank.type[0].toUpperCase()}${tank.type.substring(1)} · ${tank.volumeLiters.toStringAsFixed(0)} L · ${InhabitantStore.instance.forTank(tank.id).length} inhabitants',
                                  style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          Chip(
                            label: Text(health),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: switch (level) {
                              WaterAlertLevel.normal => const Color(0xFF2E9B7A).withValues(alpha: 0.14),
                              WaterAlertLevel.warning => const Color(0xFFF4B24C).withValues(alpha: 0.16),
                              WaterAlertLevel.danger => const Color(0xFFE06262).withValues(alpha: 0.16),
                              WaterAlertLevel.unknown => colors.surfaceContainerHighest,
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
          ],
        );
      },
    );
  }
}
