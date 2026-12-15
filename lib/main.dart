import 'package:material_ui/material_ui.dart';

import 'package:finalprojectfall2026/models/auth_repository.dart';
import 'package:finalprojectfall2026/models/job_repository.dart';
import 'package:finalprojectfall2026/models/link_service.dart';
import 'package:finalprojectfall2026/models/photo_service.dart';
import 'package:finalprojectfall2026/models/settings_repository.dart';
import 'package:finalprojectfall2026/views/home_view.dart';
import 'package:finalprojectfall2026/views/login_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthRepository();
  final settings = SettingsRepository();
  await Future.wait([auth.load(), settings.load()]);
  runApp(JobsMarketApp(
    jobRepository: JobRepository(),
    linkService: LinkService(),
    auth: auth,
    settings: settings,
    photos: PhotoService(),
  ));
}

class JobsMarketApp extends StatelessWidget {
  const JobsMarketApp({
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
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([auth, settings]),
      builder: (context, _) {
        final seed = settings.themeColor.color;
        return MaterialApp(
          title: 'Jobs Market & Salaries',
          debugShowCheckedModeBanner: false,
          themeMode: settings.themeMode,
          theme: ThemeData(colorSchemeSeed: seed, useMaterial3: true),
          darkTheme: ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark, useMaterial3: true),
          home: auth.isSignedIn
              ? HomeScreen(
                  key: ValueKey(auth.currentUser?.username ?? 'guest'),
                  jobRepository: jobRepository,
                  linkService: linkService,
                  auth: auth,
                  settings: settings,
                  photos: photos,
                )
              : LoginScreen(auth: auth),
        );
      },
    );
  }
}
