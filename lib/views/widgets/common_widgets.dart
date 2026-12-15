import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:finalprojectfall2026/models/chart_data.dart';

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        Text(subtitle,
            style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text(label, style: t.bodySmall),
          ],
        ),
      ),
    );
  }
}

class BarChartCard extends StatelessWidget {
  const BarChartCard({super.key, required this.series});
  final ChartSeries series;

  Color _toneColor(ColorScheme cs) => switch (series.tone) {
        ChartTone.primary => cs.primary,
        ChartTone.secondary => cs.secondary,
        ChartTone.tertiary => cs.tertiary,
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final barColor = _toneColor(cs);
    final maxValue = series.bars.fold<double>(0, (m, b) => max(m, b.value));

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(series.title, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            Text(series.subtitle, style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            if (series.bars.isEmpty) const Text('Not enough data.'),
            for (final b in series.bars)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(b.label, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 8),
                        Text(b.caption, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 10,
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: FractionallySizedBox(
                        widthFactor: maxValue > 0 ? (b.value / maxValue).clamp(0.0, 1.0) : 0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Future<String?> showSearchPicker(BuildContext context, String title, List<String> options) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      var filter = '';
      return StatefulBuilder(
        builder: (context, setState) {
          final f = filter.trim().toLowerCase();
          final shown = options.where((o) => o.toLowerCase().contains(f)).toList();
          return AlertDialog(
            title: Text(title),
            content: SizedBox(
              width: double.maxFinite,
              height: 420,
              child: Column(
                children: [
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Type to filter',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) => setState(() => filter = v),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (_, i) => ListTile(
                        title: Text(shown[i]),
                        onTap: () => Navigator.pop(dialogContext, shown[i]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
            ],
          );
        },
      );
    },
  );
}
