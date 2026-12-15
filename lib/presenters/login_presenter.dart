import 'package:finalprojectfall2026/models/auth_repository.dart';

abstract class LoginView {
  void showCreateMode(bool creating);
  void showBusy(bool busy);
  void showError(String? message);
}

class LoginPresenter {
  LoginPresenter(this._view, this._auth);

  final LoginView _view;
  final AuthRepository _auth;
  bool _creating = false;

  void start() => _view.showCreateMode(_creating);

  void onToggleMode() {
    _creating = !_creating;
    _view.showError(null);
    _view.showCreateMode(_creating);
  }

  Future<void> onSubmit({
    required String username,
    required String password,
    String displayName = '',
    String confirmPassword = '',
  }) async {
    if (username.trim().isEmpty || password.isEmpty) {
      _view.showError('Enter a username and password.');
      return;
    }
    if (_creating && password != confirmPassword) {
      _view.showError('Passwords don\'t match.');
      return;
    }
    await _run(() => _creating
        ? _auth.createAccount(username: username, displayName: displayName, password: password)
        : _auth.signIn(username: username, password: password));
  }

  Future<void> onGuest() => _run(_auth.continueAsGuest);

  Future<void> _run(Future<void> Function() action) async {
    _view.showError(null);
    _view.showBusy(true);
    try {
      await action();
    } on AuthException catch (e) {
      _view.showError(e.message);
    } finally {
      _view.showBusy(false);
    }
  }
}
