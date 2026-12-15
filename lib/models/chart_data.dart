enum ChartTone { primary, secondary, tertiary }

class BarItem {
  final String label;
  final double value;
  final String caption;
  const BarItem(this.label, this.value, this.caption);
}

class ChartSeries {
  final String title;
  final String subtitle;
  final List<BarItem> bars;
  final ChartTone tone;

  const ChartSeries({
    required this.title,
    required this.subtitle,
    required this.bars,
    this.tone = ChartTone.primary,
  });
}
