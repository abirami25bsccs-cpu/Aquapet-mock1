import 'package:material_ui/material_ui.dart';

import '../widgets/common/theme_mode_button.dart';

class TanksScreen extends StatelessWidget {
  const TanksScreen({super.key, required this.themeMode, required this.onThemeModeChanged});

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
            Expanded(child: Text('My tanks', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
            ThemeModeButton(themeMode: themeMode, onChanged: onThemeModeChanged),
          ],
        ),
        const SizedBox(height: 6),
        Text('Manage your aquariums and their inhabitants.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: colors.primaryContainer, shape: BoxShape.circle),
                  child: Icon(Icons.water, size: 40, color: colors.onPrimaryContainer),
                ),
                const SizedBox(height: 16),
                Text('No tanks yet', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  'Add your first aquarium to track water parameters, maintenance, and livestock.',
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.add), label: const Text('Add tank')),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
