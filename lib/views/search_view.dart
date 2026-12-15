import 'package:material_ui/material_ui.dart';

import 'package:finalprojectfall2026/models/job_listing.dart';
import 'package:finalprojectfall2026/presenters/search_presenter.dart';
import 'package:finalprojectfall2026/utils/formatters.dart';
import 'package:finalprojectfall2026/views/widgets/common_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.jobs});
  final List<JobListing> jobs;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> implements SearchView {
  late final SearchPresenter _presenter;
  final _controller = TextEditingController();
  List<JobListing> _results = const [];
  String _summary = '';
  bool _sortBySalary = true;

  @override
  void initState() {
    super.initState();
    _presenter = SearchPresenter(this, widget.jobs);
    _presenter.start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void showResults(List<JobListing> results, String summary) => setState(() {
        _results = results;
        _summary = summary;
      });

  @override
  void showSortOrder({required bool bySalary}) => setState(() => _sortBySalary = bySalary);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          ScreenHeader(
            title: 'Job Search',
            subtitle: 'Search ${_presenter.totalJobs} cleaned listings by job title',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            onChanged: _presenter.onQueryChanged,
            decoration: InputDecoration(
              labelText: 'Job title (e.g. Android, Data, Senior)',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        _presenter.onQueryChanged('');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Highest salary'),
                selected: _sortBySalary,
                onSelected: (_) => _presenter.onSortChanged(bySalary: true),
              ),
              ChoiceChip(
                label: const Text('Company A–Z'),
                selected: !_sortBySalary,
                onSelected: (_) => _presenter.onSortChanged(bySalary: false),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(_summary,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: _results.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => JobCard(job: _results[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job});
  final JobListing job;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final salary = job.minSalary == job.maxSalary
        ? money(job.minSalary)
        : '${money(job.minSalary)} – ${money(job.maxSalary)}';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(job.title, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(job.company + (job.companyScore != null ? '  ·  ★ ${job.companyScore}' : '')),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.place, size: 16),
                const SizedBox(width: 4),
                Expanded(child: Text(job.location)),
              ],
            ),
            const SizedBox(height: 6),
            Text(salary, style: t.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: cs.primary)),
            Text(job.salaryText, style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
