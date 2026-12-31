import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../widgets/common/theme_mode_button.dart';

class _GuideEntry {
  const _GuideEntry({required this.id, required this.category, required this.title, required this.body});
  final String id;
  final String category;
  final String title;
  final String body;
}

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key, required this.themeMode, required this.onThemeModeChanged});

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  late Future<List<_GuideEntry>> _guidesFuture;
  String _selectedCategory = 'All';

  static const _fallback = [
    _GuideEntry(id: 'water-basics', category: 'Water', title: 'Healthy water basics', body: 'Keep ammonia and nitrite at 0 ppm. Do regular partial water changes.'),
    _GuideEntry(id: 'temperature', category: 'Water', title: 'Temperature stability', body: 'Avoid sudden temperature swings. Check heater and thermometer weekly.'),
  ];

  @override
  void initState() {
    super.initState();
    _guidesFuture = _loadGuides();
  }

  Future<List<_GuideEntry>> _loadGuides() async {
    try {
      final raw = await rootBundle.loadString('assets/data/care_guides.json');
      final decoded = jsonDecode(raw) as List<dynamic>;
      final entries = decoded.map((e) {
        final map = e as Map<String, dynamic>;
        return _GuideEntry(
          id: map['id'] as String? ?? '',
          category: map['category'] as String? ?? 'General',
          title: map['title'] as String? ?? 'Guide',
          body: map['body'] as String? ?? '',
        );
      }).toList();
      return entries.isEmpty ? _fallback : entries;
    } catch (_) {
      return _fallback;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return FutureBuilder<List<_GuideEntry>>(
      future: _guidesFuture,
      builder: (context, snapshot) {
        final guides = snapshot.data ?? const <_GuideEntry>[];
        final categories = <String>['All', ...{for (final g in guides) g.category}];
        final filtered = _selectedCategory == 'All' ? guides : guides.where((g) => g.category == _selectedCategory).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              children: [
                Expanded(child: Text('Care guide', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
                ThemeModeButton(themeMode: widget.themeMode, onChanged: widget.onThemeModeChanged),
              ],
            ),
            const SizedBox(height: 6),
            Text('Offline tips for a healthy aquarium.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
            const SizedBox(height: 14),
            if (snapshot.connectionState == ConnectionState.waiting)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(child: Text('Loading guides...', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant))),
              )
            else ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in categories)
                    ChoiceChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (_) => setState(() => _selectedCategory = category),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('No guides in this category.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                  ),
                )
              else
                for (final g in filtered) ...[
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        child: Icon(switch (g.category) {
                          'Water' => Icons.water_drop_outlined,
                          'Feeding' => Icons.restaurant_outlined,
                          'Troubleshooting' => Icons.build_outlined,
                          'Maintenance' => Icons.cleaning_services_outlined,
                          _ => Icons.menu_book_outlined,
                        }),
                      ),
                      title: Text(g.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('${g.category}\n${g.body}'),
                      ),
                      isThreeLine: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ],
        );
      },
    );
  }
}
