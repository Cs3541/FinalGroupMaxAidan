import 'package:finalprojectfall2026/models/analytics.dart';
import 'package:finalprojectfall2026/models/chart_data.dart';
import 'package:finalprojectfall2026/models/job_listing.dart';
import 'package:finalprojectfall2026/utils/formatters.dart';

class CityComparison {
  const CityComparison({required this.a, required this.b, required this.verdict, required this.lowSample});
  final CityStat a;
  final CityStat b;
  final String verdict;
  final bool lowSample;
}

class CityRanking {
  const CityRanking({required this.headline, required this.note, required this.minListings, required this.chart});
  final String headline;
  final String note;
  final double minListings;
  final ChartSeries chart;
}

abstract class CityView {
  void showSelectedCities(String cityA, String cityB);
  void showComparison(CityComparison? comparison);
  void showRanking(CityRanking ranking);
}

class CityPresenter {
  CityPresenter(this._view, List<JobListing> jobs) : _stats = cityStats(jobs) {
    _byName = {for (final s in _stats) s.city: s};
    cityNames = _stats.map((s) => s.city).toList()..sort();
  }

  final CityView _view;
  final List<CityStat> _stats;
  late final Map<String, CityStat> _byName;
  late final List<String> cityNames;
  String _cityA = '', _cityB = '';
  double _minListings = 5;

  void start() {
    final byCount = [..._stats]..sort((a, b) => b.count.compareTo(a.count));
    if (byCount.isNotEmpty) _cityA = byCount[0].city;
    if (byCount.length > 1) _cityB = byCount[1].city;
    _showComparison();
    _showRanking();
  }

  void onCityPicked({required bool first, required String city}) {
    if (first) {
      _cityA = city;
    } else {
      _cityB = city;
    }
    _showComparison();
  }

  void onMinListingsChanged(double value) {
    _minListings = value;
    _showRanking();
  }

  void _showComparison() {
    _view.showSelectedCities(_cityA, _cityB);
    final a = _byName[_cityA];
    final b = _byName[_cityB];
    if (a == null || b == null) {
      _view.showComparison(null);
      return;
    }

    String verdict;
    if (a.avg == b.avg) {
      verdict = 'Both cities pay the same on average.';
    } else {
      final win = a.avg > b.avg ? a : b;
      final lose = a.avg > b.avg ? b : a;
      final diff = win.avg - lose.avg;
      final pct = (diff / lose.avg * 100).toStringAsFixed(1);
      verdict = '${win.city} pays ${money(diff)} more on average (+$pct%).';
    }
    _view.showComparison(CityComparison(
      a: a,
      b: b,
      verdict: verdict,
      lowSample: a.count < 5 || b.count < 5,
    ));
  }

  void _showRanking() {
    final min = _minListings.round();
    final ranked = _stats.where((s) => s.count >= min).toList()
      ..sort((a, b) => b.avg.compareTo(a.avg));
    final top = ranked.isEmpty ? null : ranked.first;

    _view.showRanking(CityRanking(
      headline: top == null
          ? 'No city has that many listings.'
          : '${top.city}: ${money(top.avg)} average across ${top.count} listings',
      note: 'Only cities with at least $min listings (${ranked.length} cities). '
          'This keeps one-off listings from skewing the ranking.',
      minListings: _minListings,
      chart: ChartSeries(
        title: 'Top 15 cities by average salary',
        subtitle: "Average of each listing's salary range (number of listings)",
        bars: ranked
            .take(15)
            .map((s) => BarItem('${s.city} (${s.count})', s.avg, compactMoney(s.avg)))
            .toList(),
      ),
    ));
  }
}
