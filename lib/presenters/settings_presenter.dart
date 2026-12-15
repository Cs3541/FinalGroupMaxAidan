import 'package:finalprojectfall2026/models/auth_repository.dart';

abstract class SettingsView {
  void showUser(UserProfile user);
}

class SettingsPresenter {
  SettingsPresenter(this._view, this._auth);

  final SettingsView _view;
  final AuthRepository _auth;

  void start() {
    _auth.addListener(_refresh);
    _refresh();
  }

  void dispose() => _auth.removeListener(_refresh);

  void _refresh() {
    final user = _auth.currentUser;
    if (user != null) _view.showUser(user);
  }

  Future<void> onLogOut() => _auth.signOut();
}
