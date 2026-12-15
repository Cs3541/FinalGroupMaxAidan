import 'package:finalprojectfall2026/models/job_listing.dart';
import 'package:finalprojectfall2026/models/job_repository.dart';
import 'package:finalprojectfall2026/models/link_service.dart';

class DatasetCredit {
  const DatasetCredit({required this.title, required this.author, required this.url});
  final String title;
  final String author;
  final String url;
}

class ReportRow {
  const ReportRow(this.label, this.value, {this.emphasized = false});
  final String label;
  final int value;
  final bool emphasized;
}

abstract class CreditsView {
  void showCredits(DatasetCredit credit, List<ReportRow> cleaningRows);
  void showMessage(String message);
}

class CreditsPresenter {
  CreditsPresenter(this._view, this._report, this._links);

  final CreditsView _view;
  final CleaningReport _report;
  final LinkService _links;
  bool _disposed = false;

  void start() {
    _view.showCredits(
      const DatasetCredit(
        title: JobRepository.datasetTitle,
        author: JobRepository.datasetAuthor,
        url: JobRepository.datasetUrl,
      ),
      [
        ReportRow('Rows in the original file', _report.totalRows),
        ReportRow('Removed: incomplete (missing company, title, location or salary)', _report.incomplete),
        ReportRow('Removed: improperly formatted (wrong column count or unreadable salary)', _report.badFormat),
        ReportRow('Removed: duplicate listings', _report.duplicates),
        ReportRow('Clean rows used by the app', _report.kept, emphasized: true),
      ],
    );
  }

  Future<void> onOpenDatasetPressed() async {
    final ok = await _links.open(JobRepository.datasetUrl);
    if (!ok && !_disposed) _view.showMessage('Could not open the link.');
  }

  void dispose() => _disposed = true;
}
