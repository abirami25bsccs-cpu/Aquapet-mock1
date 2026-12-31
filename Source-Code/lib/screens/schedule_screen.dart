import 'package:material_ui/material_ui.dart';

import '../widgets/common/theme_mode_button.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key, required this.themeMode, required this.onThemeModeChanged});

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            Expanded(child: Text('Care schedule', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
            ThemeModeButton(themeMode: themeMode, onChanged: onThemeModeChanged),
          ],
        ),
        const SizedBox(height: 6),
        Text('Stay on top of water changes, feeding, and tests.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
        const SizedBox(height: 20),
        _TaskTile(icon: Icons.water_drop_outlined, title: 'Water change', subtitle: 'Keep water fresh and safe', color: colors.primaryContainer, iconColor: colors.onPrimaryContainer),
        const SizedBox(height: 10),
        _TaskTile(icon: Icons.science_outlined, title: 'Water test', subtitle: 'Check pH, ammonia, nitrite, nitrate', color: colors.tertiaryContainer, iconColor: colors.onTertiaryContainer),
        const SizedBox(height: 10),
        _TaskTile(icon: Icons.restaurant_outlined, title: 'Feeding log', subtitle: 'Track feeding for healthy fish', color: colors.secondaryContainer, iconColor: colors.onSecondaryContainer),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: colors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text('Add a tank first, then schedule care tasks. Reminders will appear here.', style: text.bodyMedium)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.icon, required this.title, required this.subtitle, required this.color, required this.iconColor});
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
