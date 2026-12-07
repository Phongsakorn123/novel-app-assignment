import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/AppLocalization.dart';
import '../../models/AppLanguage.dart';
import '../../models/AppThemeMode.dart';
import '../../viewmodel/AppLanguageViewModel.dart';
import '../../viewmodel/SettingsViewModel.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settingsViewModel,
    required this.languageViewModel,
  });

  final SettingsViewModel settingsViewModel;
  final AppLanguageViewModel languageViewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([settingsViewModel, languageViewModel]),
    builder: (context, _) {
      final l10n = AppLocalization.of(context)!;
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            l10n.settings,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 22),
          Text(l10n.appearance, style: Theme.of(context).textTheme.titleMedium),
          SegmentedButton<AppThemeMode>(
            segments: [
              ButtonSegment(
                value: AppThemeMode.system,
                label: Text(l10n.themeSystem),
              ),
              ButtonSegment(
                value: AppThemeMode.light,
                label: Text(l10n.themeLight),
              ),
              ButtonSegment(
                value: AppThemeMode.dark,
                label: Text(l10n.themeDark),
              ),
            ],
            selected: {settingsViewModel.state},
            onSelectionChanged: (selection) =>
                settingsViewModel.set(selection.first),
          ),
          const Divider(),
          Text(l10n.language, style: Theme.of(context).textTheme.titleMedium),
          SegmentedButton<AppLanguage>(
            segments: [
              ButtonSegment(
                value: AppLanguage.english,
                label: Text(l10n.languageEnglish),
              ),
              ButtonSegment(
                value: AppLanguage.thai,
                label: Text(l10n.languageThai),
              ),
            ],
            selected: {languageViewModel.state},
            onSelectionChanged: (selection) =>
                languageViewModel.set(selection.first),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.public),
            title: Text(l10n.publicDomainLibrary),
            subtitle: Text(l10n.libraryDescription),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.papertrailAbout),
            subtitle: Text(l10n.appDescription),
          ),
        ],
      );
    },
  );
}
