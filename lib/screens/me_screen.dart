import 'package:material_ui/material_ui.dart';

import '../content/content.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Settings available today. Voice, reminders, sign-in and Premium come later.
class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final ui = app.ui;
    final sizes = ui.list('textSizes');
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          child: Semantics(header: true, child: Text(ui.s('meTitle'), style: AppText.title())),
        ),
        SurfaceCard(
          radius: 18,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(ui.s('language'), style: AppText.bodyStrong()),
              const SizedBox(height: 10),
              SegmentedButton<String>(
                segments: [
                  for (final entry in supportedLanguages.entries)
                    ButtonSegment<String>(value: entry.key, label: Text(entry.value)),
                ],
                selected: {app.language},
                showSelectedIcon: false,
                onSelectionChanged: (s) => app.setLanguage(s.first),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          radius: 18,
          padding: const EdgeInsets.fromLTRB(16, 4, 10, 4),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(ui.s('includeFatima'), style: AppText.bodyStrong()),
            value: app.fatimaPrayer,
            onChanged: app.setFatimaPrayer,
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          radius: 18,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(ui.s('textSize'), style: AppText.bodyStrong()),
              const SizedBox(height: 10),
              SegmentedButton<int>(
                segments: [
                  for (var i = 0; i < sizes.length; i++)
                    ButtonSegment<int>(value: i, label: Text(sizes[i])),
                ],
                selected: {app.textSize},
                showSelectedIcon: false,
                onSelectionChanged: (s) => app.setTextSize(s.first),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(ui.s('comingNext'), style: AppText.small()),
        ),
      ],
    );
  }
}
