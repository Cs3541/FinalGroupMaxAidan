import 'package:material_ui/material_ui.dart';

import 'package:finalprojectfall2026/models/auth_repository.dart';
import 'package:finalprojectfall2026/models/job_listing.dart';
import 'package:finalprojectfall2026/models/job_repository.dart';
import 'package:finalprojectfall2026/models/link_service.dart';
import 'package:finalprojectfall2026/models/photo_service.dart';
import 'package:finalprojectfall2026/models/settings_repository.dart';
import 'package:finalprojectfall2026/presenters/home_presenter.dart';
import 'package:finalprojectfall2026/views/city_view.dart';
import 'package:finalprojectfall2026/views/credits_view.dart';
import 'package:finalprojectfall2026/views/search_view.dart';
import 'package:finalprojectfall2026/views/settings_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.jobRepository,
    required this.linkService,
    required this.auth,
    required this.settings,
    required this.photos,
  });

  final JobRepository jobRepository;
  final LinkService linkService;
  final AuthRepository auth;
  final SettingsRepository settings;
  final PhotoService photos;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> implements HomeView {
  late final HomePresenter _presenter;
  bool _loading = true;
  Dataset? _dataset;
  String? _error;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _presenter = HomePresenter(this, widget.jobRepository);
    _presenter.start();
  }

  @override
  void dispose() {
    _presenter.dispose();
    super.dispose();
  }

  @override
  void showLoading() => setState(() => _loading = true);

  @override
  void showDataset(Dataset dataset) => setState(() {
        _dataset = dataset;
        _loading = false;
      });

  @override
  void showError(String message) => setState(() {
        _error = message;
        _loading = false;
      });

  @override
  void showTab(int index) => setState(() => _tab = index);

  Widget _body() {
    if (_error != null) return ErrorMessage(message: _error!);
    final data = _dataset;
    if (_loading || data == null) return const Center(child: CircularProgressIndicator());
    return IndexedStack(
      index: _tab,
      children: [
        SearchScreen(jobs: data.jobs),
        CityScreen(jobs: data.jobs),
        SettingsScreen(auth: widget.auth, settings: widget.settings, photos: widget.photos),
        CreditsScreen(report: data.report, linkService: widget.linkService),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _body()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _presenter.onTabSelected,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.location_city), label: 'Cities'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
          NavigationDestination(icon: Icon(Icons.info_outline), label: 'Credits'),
        ],
      ),
    );
  }
}

class ErrorMessage extends StatelessWidget {
  const ErrorMessage({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Couldn't load the dataset", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('Make sure the CSV is at ${JobRepository.assetPath} and listed under assets in '
              'pubspec.yaml.\n\nDetails: $message'),
        ],
      ),
    );
  }
}
