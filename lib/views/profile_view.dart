import 'package:material_ui/material_ui.dart';

import 'package:finalprojectfall2026/models/auth_repository.dart';
import 'package:finalprojectfall2026/models/photo_service.dart';
import 'package:finalprojectfall2026/presenters/profile_presenter.dart';
import 'package:finalprojectfall2026/views/widgets/profile_avatar.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.auth, required this.photos});
  final AuthRepository auth;
  final PhotoService photos;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> implements ProfileView {
  late final ProfilePresenter _presenter;
  UserProfile? _user;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _presenter = ProfilePresenter(this, widget.auth, widget.photos);
    _presenter.start();
  }

  @override
  void dispose() {
    _presenter.dispose();
    super.dispose();
  }

  @override
  void showUser(UserProfile user) {
    if (mounted) setState(() => _user = user);
  }

  @override
  void showBusy(bool busy) {
    if (mounted) setState(() => _busy = busy);
  }

  @override
  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _choosePhoto() async {
    final hasPhoto = _user?.photo != null;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from photos'),
              onTap: () {
                Navigator.pop(sheetContext);
                _presenter.onPickPhoto(PhotoSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(sheetContext);
                _presenter.onPickPhoto(PhotoSource.camera);
              },
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Remove picture'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _presenter.onRemovePhoto();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _editName() async {
    final controller = TextEditingController(text: _user?.displayName);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Display name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (v) => Navigator.pop(dialogContext, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null) await _presenter.onRename(name);
  }

  Future<void> _changePassword() async {
    final current = TextEditingController();
    final next = TextEditingController();
    final confirm = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: current,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Current password')),
            TextField(
                controller: next,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New password')),
            TextField(
                controller: confirm,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Confirm new password')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final ok = await _presenter.onChangePassword(current.text, next.text, confirm.text);
              if (ok && dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
    current.dispose();
    next.dispose();
    confirm.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: Stack(
                    children: [
                      ProfileAvatar(user: user, radius: 56),
                      if (!user.isGuest)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: IconButton.filled(
                            tooltip: 'Change profile picture',
                            onPressed: _busy ? null : _choosePhoto,
                            icon: const Icon(Icons.photo_camera, size: 20),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(user.displayName,
                    textAlign: TextAlign.center,
                    style: t.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                if (!user.isGuest)
                  Text('@${user.username}',
                      textAlign: TextAlign.center, style: TextStyle(color: cs.onSurfaceVariant)),
                const SizedBox(height: 24),
                if (user.isGuest)
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('You\'re browsing as a guest', style: t.titleMedium),
                          const SizedBox(height: 6),
                          const Text(
                              'Create an account to set your name and profile picture. They stay saved on this device.'),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _presenter.onCreateAccount();
                            },
                            child: const Text('Create an account'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Card(
                    margin: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.badge_outlined),
                          title: const Text('Display name'),
                          subtitle: Text(user.displayName),
                          trailing: const Icon(Icons.edit_outlined),
                          onTap: _busy ? null : _editName,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.image_outlined),
                          title: const Text('Profile picture'),
                          subtitle: Text(user.photo == null ? 'Not set' : 'Tap to change'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _busy ? null : _choosePhoto,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.password),
                          title: const Text('Change password'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _busy ? null : _changePassword,
                        ),
                        if (user.createdAt != null) ...[
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.calendar_today_outlined),
                            title: const Text('Member since'),
                            subtitle: Text(
                                '${_months[user.createdAt!.month - 1]} ${user.createdAt!.day}, ${user.createdAt!.year}'),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
