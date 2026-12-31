import 'package:material_ui/material_ui.dart';

import '../widgets/common/theme_mode_button.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key, required this.themeMode, required this.onThemeModeChanged});

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final guides = const [
      (title: 'Healthy water basics', body: 'Keep ammonia and nitrite at 0 ppm. Do regular partial water changes.', icon: Icons.water_drop_outlined),
      (title: 'Temperature stability', body: 'Avoid sudden temperature swings. Check heater and thermometer weekly.', icon: Icons.thermostat_outlined),
      (title: 'Feeding wisely', body: 'Feed small amounts your fish finish in 1-2 minutes to reduce waste.', icon: Icons.restaurant_outlined),
      (title: 'Tank cycling', body: 'Cycle a new tank before adding many fish to build beneficial bacteria.', icon: Icons.autorenew_outlined),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            Expanded(child: Text('Care guide', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
            ThemeModeButton(themeMode: themeMode, onChanged: onThemeModeChanged),
          ],
        ),
        const SizedBox(height: 6),
        Text('Simple tips for a healthy aquarium.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
        const SizedBox(height: 16),
        for (final g in guides) ...[
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(backgroundColor: colors.primaryContainer, foregroundColor: colors.onPrimaryContainer, child: Icon(g.icon)),
              title: Text(g.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: Text(g.body)),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
