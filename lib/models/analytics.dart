import 'dart:math';

import 'package:finalprojectfall2026/models/job_listing.dart';

class CityStat {
  final String city;
  final int count;
  final double avg;
  final double median;
  final double highest;
  const CityStat({
    required this.city,
    required this.count,
    required this.avg,
    required this.median,
    required this.highest,
  });
}

Map<K, List<T>> groupItems<T, K>(Iterable<T> items, K Function(T) keyOf) {
  final map = <K, List<T>>{};
  for (final item in items) {
    map.putIfAbsent(keyOf(item), () => <T>[]).add(item);
  }
  return map;
}

Map<String, int> countBy<T>(Iterable<T> items, String Function(T) keyOf) {
  final map = <String, int>{};
  for (final item in items) {
    final k = keyOf(item);
    map[k] = (map[k] ?? 0) + 1;
  }
  return map;
}

double average(Iterable<double> xs) {
  var sum = 0.0;
  var n = 0;
  for (final x in xs) {
    sum += x;
    n++;
  }
  return n == 0 ? 0 : sum / n;
}

double median(List<double> sorted) {
  if (sorted.isEmpty) return 0;
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2;
}

List<CityStat> cityStats(List<JobListing> jobs) {
  final groups = groupItems<JobListing, String>(jobs.where((j) => j.isCity), (j) => j.location);
  return groups.entries.map((e) {
    final s = e.value.map((j) => j.avgSalary).toList()..sort();
    return CityStat(
      city: e.key,
      count: e.value.length,
      avg: average(s),
      median: median(s),
      highest: s.last,
    );
  }).toList();
}

final _managerRx = RegExp(r'\b(manager|director|head|vp)\b', caseSensitive: false);
final _leadRx = RegExp(r'\b(principal|staff|lead|architect|distinguished)\b', caseSensitive: false);
final _seniorRx = RegExp(r'\b(senior|sr)\b', caseSensitive: false);
final _juniorRx = RegExp(r'\b(junior|jr|entry|intern|graduate|grad|associate)\b', caseSensitive: false);

String seniorityOf(String title) {
  if (_managerRx.hasMatch(title)) return 'Manager / Director';
  if (_leadRx.hasMatch(title)) return 'Lead / Staff / Principal';
  if (_seniorRx.hasMatch(title)) return 'Senior';
  if (_juniorRx.hasMatch(title)) return 'Junior / Entry';
  return 'Mid-level / Not stated';
}

const ratingBuckets = ['Below 3.0', '3.0 – 3.4', '3.5 – 3.9', '4.0 – 4.4', '4.5 – 5.0'];

String ratingBucket(double score) {
  if (score < 3.0) return ratingBuckets[0];
  if (score < 3.5) return ratingBuckets[1];
  if (score < 4.0) return ratingBuckets[2];
  if (score < 4.5) return ratingBuckets[3];
  return ratingBuckets[4];
}

const salaryBuckets = [
  'Under \$75K',
  '\$75K – 100K',
  '\$100K – 125K',
  '\$125K – 150K',
  '\$150K – 200K',
  '\$200K +',
];

int salaryBucket(double v) {
  if (v < 75000) return 0;
  if (v < 100000) return 1;
  if (v < 125000) return 2;
  if (v < 150000) return 3;
  if (v < 200000) return 4;
  return 5;
}

double pearson(List<double> xs, List<double> ys) {
  if (xs.length < 3 || xs.length != ys.length) return 0;
  final mx = average(xs);
  final my = average(ys);
  var num = 0.0, dx = 0.0, dy = 0.0;
  for (var i = 0; i < xs.length; i++) {
    final a = xs[i] - mx;
    final b = ys[i] - my;
    num += a * b;
    dx += a * a;
    dy += b * b;
  }
  return (dx == 0 || dy == 0) ? 0 : num / sqrt(dx * dy);
}

String describeCorrelation(double r) {
  final a = r.abs();
  if (a < 0.1) return 'no real correlation';
  final strength = a < 0.3 ? 'weak' : (a < 0.5 ? 'moderate' : 'strong');
  return '$strength ${r > 0 ? 'positive' : 'negative'} correlation';
}
