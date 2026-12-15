import 'package:finalprojectfall2026/models/analytics.dart';
import 'package:finalprojectfall2026/models/job_listing.dart';
import 'package:finalprojectfall2026/utils/formatters.dart';

abstract class SearchView {
  void showResults(List<JobListing> results, String summary);
  void showSortOrder({required bool bySalary});
}

class SearchPresenter {
  SearchPresenter(this._view, this._jobs);

  final SearchView _view;
  final List<JobListing> _jobs;
  String _query = '';
  bool _sortBySalary = true;

  int get totalJobs => _jobs.length;

  void start() {
    _view.showSortOrder(bySalary: _sortBySalary);
    _search();
  }

  void onQueryChanged(String query) {
    _query = query;
    _search();
  }

  void onSortChanged({required bool bySalary}) {
    _sortBySalary = bySalary;
    _view.showSortOrder(bySalary: bySalary);
    _search();
  }

  void _search() {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      _view.showResults(const [], 'Type a job title to see matching companies, locations and salaries.');
      return;
    }

    final results = _jobs.where((j) => j.title.toLowerCase().contains(q)).toList();
    if (_sortBySalary) {
      results.sort((a, b) => b.avgSalary.compareTo(a.avgSalary));
    } else {
      results.sort((a, b) => a.company.toLowerCase().compareTo(b.company.toLowerCase()));
    }

    final summary = results.isEmpty
        ? 'No jobs match "${_query.trim()}".'
        : '${results.length} matching jobs · average ${money(average(results.map((j) => j.avgSalary)))}';
    _view.showResults(results, summary);
  }
}
