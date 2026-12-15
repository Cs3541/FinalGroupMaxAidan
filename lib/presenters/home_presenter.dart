import 'package:finalprojectfall2026/models/job_listing.dart';
import 'package:finalprojectfall2026/models/job_repository.dart';

abstract class HomeView {
  void showLoading();
  void showDataset(Dataset dataset);
  void showError(String message);
  void showTab(int index);
}

class HomePresenter {
  HomePresenter(this._view, this._jobRepository);

  final HomeView _view;
  final JobRepository _jobRepository;
  bool _disposed = false;

  Future<void> start() async {
    _view.showLoading();
    try {
      final dataset = await _jobRepository.loadDataset();
      if (!_disposed) _view.showDataset(dataset);
    } catch (e) {
      if (!_disposed) _view.showError(e.toString());
    }
  }

  void onTabSelected(int index) => _view.showTab(index);

  void dispose() => _disposed = true;
}
