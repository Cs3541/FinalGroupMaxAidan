import 'package:finalprojectfall2026/models/auth_repository.dart';
import 'package:finalprojectfall2026/models/photo_service.dart';

abstract class ProfileView {
  void showUser(UserProfile user);
  void showBusy(bool busy);
  void showMessage(String message);
}

class ProfilePresenter {
  ProfilePresenter(this._view, this._auth, this._photos);

  final ProfileView _view;
  final AuthRepository _auth;
  final PhotoService _photos;

  void start() {
    _auth.addListener(_refresh);
    _refresh();
  }

  void dispose() => _auth.removeListener(_refresh);

  void _refresh() {
    final user = _auth.currentUser;
    if (user != null) _view.showUser(user);
  }

  Future<void> onPickPhoto(PhotoSource source) async {
    try {
      final bytes = await _photos.pick(source);
      if (bytes == null) return;
      await _guard(() => _auth.updatePhoto(bytes), 'Profile picture updated');
    } catch (e) {
      _view.showMessage(source == PhotoSource.camera
          ? 'Couldn\'t open the camera on this device.'
          : 'Couldn\'t open your photos.');
    }
  }

  Future<void> onRemovePhoto() => _guard(() => _auth.updatePhoto(null), 'Profile picture removed');

  Future<void> onRename(String name) => _guard(() => _auth.updateDisplayName(name), 'Name updated');

  Future<bool> onChangePassword(String current, String next, String confirm) async {
    if (next != confirm) {
      _view.showMessage('New passwords don\'t match.');
      return false;
    }
    return _guard(() => _auth.changePassword(current: current, next: next), 'Password changed');
  }

  Future<void> onCreateAccount() => _auth.signOut();

  Future<bool> _guard(Future<void> Function() action, String success) async {
    _view.showBusy(true);
    try {
      await action();
      _view.showMessage(success);
      return true;
    } on AuthException catch (e) {
      _view.showMessage(e.message);
      return false;
    } finally {
      _view.showBusy(false);
    }
  }
}
