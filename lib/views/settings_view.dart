import 'package:material_ui/material_ui.dart';

import 'package:finalprojectfall2026/models/auth_repository.dart';
import 'package:finalprojectfall2026/models/photo_service.dart';
import 'package:finalprojectfall2026/models/settings_repository.dart';
import 'package:finalprojectfall2026/presenters/settings_presenter.dart';
import 'package:finalprojectfall2026/views/profile_view.dart';
import 'package:finalprojectfall2026/views/widgets/appearance_settings.dart';
import 'package:finalprojectfall2026/views/widgets/common_widgets.dart';
import 'package:finalprojectfall2026/views/widgets/profile_avatar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.auth,
    required this.settings,
    required this.photos,
  });

  final AuthRepository auth;
  final SettingsRepository settings;
  final PhotoService photos;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> implements SettingsView {
  late final SettingsPresenter _presenter;
  UserProfile? _user;

  @override
  void initState() {
    super.initState();
    _presenter = SettingsPresenter(this, widget.auth);
    _presenter.start();
  }

  @override
  void dispose() {
    _presenter.dispose();
    super.dispose();
  }

  @override
  void showUser(UserProfile user) => setState(() => _user = user);

  void _openProfile() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ProfileScreen(auth: widget.auth, photos: widget.photos),
    ));
  }

  Future<void> _confirmLogOut() async {
    final guest = _user?.isGuest ?? false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(guest ? 'Leave guest mode?' : 'Log out?'),
        content: Text(guest
            ? 'You\'ll go back to the sign-in screen.'
            : 'You\'ll need your username and password to sign back in.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(guest ? 'Leave' : 'Log out'),
          ),
        ],
      ),
    );
    if (ok == true) await _presenter.onLogOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const ScreenHeader(title: 'Settings', subtitle: 'Your profile and how the app looks'),
        const SizedBox(height: 16),
        if (user != null)
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: ProfileAvatar(user: user),
              title: Text(user.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(user.isGuest ? 'Browsing as a guest' : '@${user.username}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openProfile,
            ),
          ),
        const SizedBox(height: 24),
        _SectionTitle('Appearance'),
        AppearanceSettings(settings: widget.settings),
        const SizedBox(height: 28),
        _SectionTitle('Account'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.account_circle_outlined),
                title: const Text('Profile'),
                subtitle: const Text('Name, picture and password'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openProfile,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.logout, color: cs.error),
                title: Text(user?.isGuest ?? false ? 'Leave guest mode' : 'Log out',
                    style: TextStyle(color: cs.error)),
                onTap: _confirmLogOut,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary)),
    );
  }
}
