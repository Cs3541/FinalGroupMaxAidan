import 'package:material_ui/material_ui.dart';

import 'package:finalprojectfall2026/models/analytics.dart';
import 'package:finalprojectfall2026/models/job_listing.dart';
import 'package:finalprojectfall2026/presenters/city_presenter.dart';
import 'package:finalprojectfall2026/utils/formatters.dart';
import 'package:finalprojectfall2026/views/widgets/common_widgets.dart';

class CityScreen extends StatefulWidget {
  const CityScreen({super.key, required this.jobs});
  final List<JobListing> jobs;

  @override
  State<CityScreen> createState() => _CityScreenState();
}

class _CityScreenState extends State<CityScreen> implements CityView {
  late final CityPresenter _presenter;
  String _cityA = '';
  String _cityB = '';
  CityComparison? _comparison;
  CityRanking? _ranking;

  @override
  void initState() {
    super.initState();
    _presenter = CityPresenter(this, widget.jobs);
    _presenter.start();
  }

  @override
  void showSelectedCities(String cityA, String cityB) => setState(() {
        _cityA = cityA;
        _cityB = cityB;
      });

  @override
  void showComparison(CityComparison? comparison) => setState(() => _comparison = comparison);

  @override
  void showRanking(CityRanking ranking) => setState(() => _ranking = ranking);

  Future<void> _pick(bool first) async {
    final chosen = await showSearchPicker(
        context, first ? 'Choose first city' : 'Choose second city', _presenter.cityNames);
    if (chosen != null && mounted) _presenter.onCityPicked(first: first, city: chosen);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final comparison = _comparison;
    final ranking = _ranking;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ScreenHeader(
          title: 'City Comparison',
          subtitle: 'Which location pays software engineers the most?',
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Compare two cities', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pick(true),
                        child: Text(_cityA.isEmpty ? 'Pick city' : _cityA,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text('vs'),
                    ),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pick(false),
                        child: Text(_cityB.isEmpty ? 'Pick city' : _cityB,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
                if (comparison != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _CityColumn(stat: comparison.a)),
                      const SizedBox(width: 12),
                      Expanded(child: _CityColumn(stat: comparison.b)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(comparison.verdict, style: const TextStyle(fontWeight: FontWeight.bold)),
                        if (comparison.lowSample)
                          Text(
                            'Note: one of these cities has fewer than 5 listings, so the result may not be reliable.',
                            style: t.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (ranking != null) ...[
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Highest-paying city', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(ranking.headline,
                      style: t.bodyLarge?.copyWith(fontWeight: FontWeight.bold, color: cs.primary)),
                  const SizedBox(height: 4),
                  Text(ranking.note, style: t.bodySmall),
                  Slider(
                    value: ranking.minListings,
                    min: 1,
                    max: 20,
                    divisions: 19,
                    label: '${ranking.minListings.round()}',
                    onChanged: _presenter.onMinListingsChanged,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          BarChartCard(series: ranking.chart),
        ],
      ],
    );
  }
}

class _CityColumn extends StatelessWidget {
  const _CityColumn({required this.stat});
  final CityStat stat;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(stat.city,
            maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
        Text('Average: ${compactMoney(stat.avg)}'),
        Text('Median: ${compactMoney(stat.median)}'),
        Text('Highest: ${compactMoney(stat.highest)}'),
        Text('${stat.count} listings', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
