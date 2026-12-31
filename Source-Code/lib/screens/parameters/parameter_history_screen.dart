import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../services/storage/reading_store.dart';

class ParameterHistoryScreen extends StatelessWidget {
  const ParameterHistoryScreen({super.key});

  String _fmtDateTime(BuildContext context, DateTime dt) {
    final date = '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    final time = TimeOfDay.fromDateTime(dt).format(context);
    return '$date  $time';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Water quality history')),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: ReadingStore.instance,
          builder: (context, _) {
            final readings = ReadingStore.instance.readings;
            if (readings.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.show_chart_rounded, size: 52, color: colors.primary),
                          const SizedBox(height: 14),
                          Text('No readings yet', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Text(
                            'Save a water reading from the dashboard to see pH, ammonia, and temperature history here.',
                            textAlign: TextAlign.center,
                            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            // oldest -> newest for charts
            final chartReadings = readings.take(12).toList().reversed.toList();
            final phValues = chartReadings.map((r) => r.ph).toList();
            final ammoniaValues = chartReadings.map((r) => r.ammoniaPpm).toList();
            final tempValues = chartReadings.map((r) => r.temperatureC).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text('Trends', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('Latest ${math.min(readings.length, 12)} saved readings', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 900;
                    final cards = [
                      _MetricChartCard(
                        title: 'pH',
                        unit: 'pH',
                        color: const Color(0xFF0A84A5),
                        values: phValues,
                        minHint: 6.5,
                        maxHint: 8.0,
                      ),
                      _MetricChartCard(
                        title: 'Ammonia',
                        unit: 'ppm',
                        color: const Color(0xFFF4B24C),
                        values: ammoniaValues,
                        minHint: 0,
                        maxHint: 0.5,
                      ),
                      _MetricChartCard(
                        title: 'Temperature',
                        unit: '°C',
                        color: const Color(0xFF2E9B7A),
                        values: tempValues,
                        minHint: 22,
                        maxHint: 30,
                      ),
                    ];
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (int i = 0; i < cards.length; i++) ...[
                            Expanded(child: cards[i]),
                            if (i != cards.length - 1) const SizedBox(width: 12),
                          ],
                        ],
                      );
                    }
                    return Column(
                      children: [
                        for (int i = 0; i < cards.length; i++) ...[
                          cards[i],
                          if (i != cards.length - 1) const SizedBox(height: 12),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text('Saved readings', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                for (final r in readings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.schedule, size: 18, color: colors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _fmtDateTime(context, r.loggedAt),
                                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                _ValueChip(label: 'pH', value: r.ph == null ? '--' : r.ph!.toStringAsFixed(2), unit: '', color: const Color(0xFF0A84A5)),
                                _ValueChip(label: 'Ammonia', value: r.ammoniaPpm == null ? '--' : r.ammoniaPpm!.toStringAsFixed(2), unit: 'ppm', color: const Color(0xFFF4B24C)),
                                _ValueChip(label: 'Temp', value: r.temperatureC == null ? '--' : r.temperatureC!.toStringAsFixed(1), unit: '°C', color: const Color(0xFF2E9B7A)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MetricChartCard extends StatelessWidget {
  const _MetricChartCard({
    required this.title,
    required this.unit,
    required this.color,
    required this.values,
    required this.minHint,
    required this.maxHint,
  });

  final String title;
  final String unit;
  final Color color;
  final List<double?> values;
  final double minHint;
  final double maxHint;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final nonNull = values.whereType<double>().toList();
    final latest = nonNull.isEmpty ? null : nonNull.last;
    final minV = nonNull.isEmpty ? null : nonNull.reduce(math.min);
    final maxV = nonNull.isEmpty ? null : nonNull.reduce(math.max);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                  child: Text(unit, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              latest == null ? 'No data' : 'Latest: ${latest.toStringAsFixed(2)} $unit',
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 140,
              width: double.infinity,
              child: CustomPaint(
                painter: _LineChartPainter(
                  values: values,
                  color: color,
                  gridColor: colors.outlineVariant,
                  minHint: minHint,
                  maxHint: maxHint,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Min: ${minV?.toStringAsFixed(2) ?? '--'}', style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                Text('Max: ${maxV?.toStringAsFixed(2) ?? '--'}', style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.values,
    required this.color,
    required this.gridColor,
    required this.minHint,
    required this.maxHint,
  });

  final List<double?> values;
  final Color color;
  final Color gridColor;
  final double minHint;
  final double maxHint;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (int i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = <Offset>[];
    final nonNull = values.whereType<double>().toList();
    if (nonNull.isEmpty) return;

    double minV = nonNull.reduce(math.min);
    double maxV = nonNull.reduce(math.max);
    minV = math.min(minV, minHint);
    maxV = math.max(maxV, maxHint);
    if ((maxV - minV).abs() < 0.0001) {
      maxV = minV + 1;
      minV = minV - 1;
    }
    final range = maxV - minV;

    for (int i = 0; i < values.length; i++) {
      final v = values[i];
      if (v == null) continue;
      final x = values.length == 1 ? size.width / 2 : size.width * i / (values.length - 1);
      final y = size.height - ((v - minV) / range) * size.height;
      points.add(Offset(x, y.clamp(0, size.height)));
    }
    if (points.isEmpty) return;

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, linePaint);

    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    final dotPaint = Paint()..color = color;
    for (final p in points) {
      canvas.drawCircle(p, 3.2, dotPaint);
      canvas.drawCircle(p, 1.6, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.color != color;
  }
}

class _ValueChip extends StatelessWidget {
  const _ValueChip({required this.label, required this.value, required this.unit, required this.color});
  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: text.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(unit.isEmpty ? value : '$value $unit', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
