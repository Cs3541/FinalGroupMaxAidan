import 'package:material_ui/material_ui.dart';

import 'package:finalprojectfall2026/models/job_listing.dart';
import 'package:finalprojectfall2026/models/link_service.dart';
import 'package:finalprojectfall2026/presenters/credits_presenter.dart';
import 'package:finalprojectfall2026/views/widgets/common_widgets.dart';

class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key, required this.report, required this.linkService});
  final CleaningReport report;
  final LinkService linkService;

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> implements CreditsView {
  late final CreditsPresenter _presenter;
  DatasetCredit? _credit;
  List<ReportRow> _rows = const [];

  @override
  void initState() {
    super.initState();
    _presenter = CreditsPresenter(this, widget.report, widget.linkService);
    _presenter.start();
  }

  @override
  void dispose() {
    _presenter.dispose();
    super.dispose();
  }

  @override
  void showCredits(DatasetCredit credit, List<ReportRow> cleaningRows) => setState(() {
        _credit = credit;
        _rows = cleaningRows;
      });

  @override
  void showMessage(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final credit = _credit;
    const gap = SizedBox(height: 12);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ScreenHeader(title: 'Credits & Data', subtitle: 'Where the data comes from and how it was cleaned'),
        gap,
        if (credit != null)
          _InfoCard(
            title: 'Dataset credit',
            children: [
              Text(credit.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                'Created and published on Kaggle by ${credit.author}. All job listings and salary '
                'figures in this app come from that dataset. Credit for collecting and sharing the '
                'data goes to its original author.',
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _presenter.onOpenDatasetPressed,
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('View the dataset on Kaggle'),
                ),
              ),
            ],
          ),
        gap,
        _InfoCard(
          title: 'Data cleaning (Phase 1)',
          children: [
            for (final row in _rows) ...[
              if (row.emphasized) const Divider(),
              _ReportRowView(row: row),
            ],
          ],
        ),
        gap,
        const _InfoCard(
          title: 'How salaries are calculated',
          children: [
            Text(
              'Salary ranges such as "\$68K – \$94K" are averaged to one number. Hourly pay is '
              'converted to yearly pay at 2,080 hours (40 hours × 52 weeks). Amounts under \$10K or '
              'over \$1M a year are treated as errors and removed.',
            ),
          ],
        ),
        gap,
        const _InfoCard(
          title: 'Ethics & limitations',
          children: [
            Text(
              '• Salaries are estimates from job listings, not guaranteed offers.\n'
              "• Listings come from one point in time (2024) and may not reflect today's market.\n"
              '• Cities with few listings can give misleading averages, so the comparison shows listing counts.\n'
              '• This app is for educational use. Accounts, profile pictures and settings are stored only on this device.',
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ReportRowView extends StatelessWidget {
  const _ReportRowView({required this.row});
  final ReportRow row;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(row.label, style: TextStyle(fontWeight: row.emphasized ? FontWeight.bold : null)),
          ),
          const SizedBox(width: 8),
          Text('${row.value}', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
