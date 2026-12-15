import 'package:material_ui/material_ui.dart';

import 'package:finalprojectfall2026/models/settings_repository.dart';

abstract class AppearanceView {
  void showAppearance({required ThemeMode mode, required int colorIndex});
}

class AppearancePresenter {
  AppearancePresenter(this._view, this._settings);

  final AppearanceView _view;
  final SettingsRepository _settings;

  List<AppThemeColor> get colors => SettingsRepository.colors;

  void start() {
    _settings.addListener(_refresh);
    _refresh();
  }

  void dispose() => _settings.removeListener(_refresh);

  void _refresh() =>
      _view.showAppearance(mode: _settings.themeMode, colorIndex: _settings.colorIndex);

  void onThemeModeChanged(ThemeMode mode) => _settings.setThemeMode(mode);

  void onColorSelected(int index) => _settings.setColorIndex(index);
}
