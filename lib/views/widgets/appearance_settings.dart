import 'package:material_ui/material_ui.dart';

import 'package:finalprojectfall2026/models/settings_repository.dart';
import 'package:finalprojectfall2026/presenters/appearance_presenter.dart';

class AppearanceSettings extends StatefulWidget {
  const AppearanceSettings({super.key, required this.settings});
  final SettingsRepository settings;

  @override
  State<AppearanceSettings> createState() => _AppearanceSettingsState();
}

class _AppearanceSettingsState extends State<AppearanceSettings> implements AppearanceView {
  late final AppearancePresenter _presenter;
  ThemeMode _mode = ThemeMode.system;
  int _colorIndex = 0;

  @override
  void initState() {
    super.initState();
    _presenter = AppearancePresenter(this, widget.settings);
    _presenter.start();
  }

  @override
  void dispose() {
    _presenter.dispose();
    super.dispose();
  }

  @override
  void showAppearance({required ThemeMode mode, required int colorIndex}) => setState(() {
        _mode = mode;
        _colorIndex = colorIndex;
      });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Mode', style: t.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('System')),
            ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Light')),
            ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Dark')),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => _presenter.onThemeModeChanged(s.first),
        ),
        const SizedBox(height: 20),
        Text('Theme color', style: t.labelLarge),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            for (var i = 0; i < _presenter.colors.length; i++)
              _ColorSwatch(
                color: _presenter.colors[i],
                selected: i == _colorIndex,
                onTap: () => _presenter.onColorSelected(i),
              ),
          ],
        ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.color, required this.selected, required this.onTap});
  final AppThemeColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${color.name} theme',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.color,
                shape: BoxShape.circle,
                border: Border.all(color: selected ? cs.onSurface : Colors.transparent, width: 3),
              ),
              child: selected ? const Icon(Icons.check, color: Colors.white) : null,
            ),
            const SizedBox(height: 4),
            Text(color.name, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
